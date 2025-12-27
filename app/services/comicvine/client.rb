# frozen_string_literal: true

module Comicvine
  class Client
    BASE_URL = "https://comicvine.gamespot.com/api"

    class Error < StandardError; end
    class RequestError < Error; end
    class ApiError < Error; end

    def initialize(api_key: nil)
      @api_key =
        api_key ||
        Rails.application.credentials.dig(:comicvine, :api_key)

      raise Error, "ComicVine API key is missing" if @api_key.nil? || @api_key.strip.empty?
    end

    def issue(resource_id, field_list: nil)
      get("issue/#{resource_id}/", field_list:)
    end

    def character_by_detail_url(api_detail_url, field_list: nil)
      # api_detail_url example:
      # "https://comicvine.gamespot.com/api/character/4005-1807/"
      path = path_from_api_detail_url(api_detail_url)
      get(path, field_list: field_list)
    end

    private

    def path_from_api_detail_url(url)
      uri = URI.parse(url)

      # "/api/character/4005-1807/" -> "character/4005-1807/"
      uri.path.sub(%r{\A/api/}, "")

    rescue URI::InvalidURIError
      raise RequestError, "Invalid api_detail_url: #{url.inspect}"
    end

    def connection
      @connection ||= Faraday.new(url: BASE_URL) do |f|
        f.response :json, content_type: /\bjson\b/
        f.adapter Faraday.default_adapter
      end
    end

    def get(path, field_list: nil)
      path = path.sub(%r{\A/+}, "")

      params = {
        api_key: @api_key,
        format: "json"
      }
      params[:field_list] = field_list if field_list.present?

      resp = connection.get(path, params) do |req|
        req.headers["User-Agent"] = "RailsComicVineApp/1.0"
        req.headers["Accept"] = "application/json"
        req.options.timeout = 10
        req.options.open_timeout = 5
      end

      unless resp.success?
        raise RequestError, "HTTP #{resp.status}: #{resp.body.is_a?(String) ? resp.body : resp.body.to_s}"
      end

      body = resp.body
      if body.is_a?(Hash) && body["status_code"] && body["status_code"] != 1
        raise ApiError, "ComicVine status_code=#{body["status_code"]} error=#{body["error"]}"
      end

      body
    rescue Faraday::Error => e
      raise RequestError, e.message
    end
  end
end
