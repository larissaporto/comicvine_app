# frozen_string_literal: true

class IssuesController < ApplicationController
  def show
    resource_id = params[:resource_id] # "4000-36430" or "4000-36544"

    props = Comicvine::IssuePageBuilder.new.build(resource_id)

    render inertia: "Issues/Show", props: props.merge(resourceId: resource_id)

  rescue Comicvine::Client::Error => e
    render inertia: "Issues/Show", props: {
      resourceId: resource_id,
      error: e.message
    }, status: :bad_gateway
  end
end
