# frozen_string_literal: true

module ApplicationHelper
  def render_markdown(text)
    renderer = Redcarpet::Render::HTML.new(filter_html: true, safe_links_only: true)
    markdown = Redcarpet::Markdown.new renderer
    # rubocop:disable-next Rails/OutputSafety
    markdown.render(text).html_safe
  end

  def format_response(response, data_type)
    return 'No answer' if response.blank?

    data_type == 'date' ? l(Date.iso8601(response)) : response
  rescue ArgumentError
    response
  end
end
