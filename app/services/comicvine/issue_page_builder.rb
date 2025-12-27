# frozen_string_literal: true

module Comicvine
  class IssuePageBuilder
    ISSUE_FIELDS = "id,name,description,image,character_credits,api_detail_url".freeze
    CHARACTER_FIELDS = "id,name,image,api_detail_url".freeze
    ALLOWED_ATTRS = %w[href title target rel].freeze

    ALLOWED_TAGS = %w[
      p br i em b strong ul ol li a blockquote
    ].freeze

    def initialize(client: Comicvine::Client.new, cache: Rails.cache)
      @client = client
      @cache = cache
      @sanitizer = Rails::Html::SafeListSanitizer.new
    end

    def build(resource_id)
      issue_data = cached_issue(resource_id)
      issue = issue_data.fetch("results")

      characters = hydrate_characters(issue["character_credits"] || [])

      {
        issue: {
          id: issue["id"],
          name: issue["name"],
          description_html: sanitize_description(issue["description"]),
          cover_image: pick_image(issue["image"])
        },
        characters: characters,
        sourceApiUrl: issue["api_detail_url"] || "#{Comicvine::Client::BASE_URL}/issue/#{resource_id}/"
      }
    end

    private

    def sanitize_description(html)
      return nil if html.nil?

      cleaned = @sanitizer.sanitize(
        html,
        tags: ALLOWED_TAGS,
        attributes: ALLOWED_ATTRS
      )
    end

    def cached_issue(resource_id)
      @cache.fetch("comicvine:issue:#{resource_id}", expires_in: 12.hours) do
        @client.issue(resource_id, field_list: ISSUE_FIELDS)
      end
    end

    def hydrate_characters(character_credits)
      character_credits.map do |c|
        details = cached_character(c["api_detail_url"])
        char = details.fetch("results")

        {
          id: char["id"],
          name: char["name"],
          image_url: pick_character_image(char["image"])
        }
      rescue StandardError
        {
          id: c["id"],
          name: c["name"],
          image_url: nil
        }
      end
    end

    def cached_character(api_detail_url)
      key = "comicvine:character:#{api_detail_url}"
      @cache.fetch(key, expires_in: 7.days) do
        @client.character_by_detail_url(api_detail_url, field_list: CHARACTER_FIELDS)
      end
    end

    def pick_image(image_hash)
      return nil unless image_hash.is_a?(Hash)
      image_hash["super_url"] || image_hash["original_url"] || image_hash["medium_url"] || image_hash["icon_url"]
    end

    def pick_character_image(image_hash)
      return nil unless image_hash.is_a?(Hash)
      image_hash["icon_url"] || image_hash["medium_url"] || image_hash["original_url"]
    end
  end
end
