# frozen_string_literal: true

require "json"

# Utility methods shared across the application.
module Utils
  module_function

  # Safely parses a JSON string.
  #
  # @param json_str [String] raw JSON payload
  # @return [Hash, nil] parsed hash or nil if parsing fails
  def parse_json(json_str)
    JSON.parse(json_str, symbolize_names: true)
  rescue JSON::ParserError => e
    ChatLogger.instance.warn("JSON parse error: #{e.message}")
    nil
  end

  # Serialises a Ruby hash to a JSON string.
  #
  # @param hash [Hash] payload to serialise
  # @return [String] JSON representation
  def to_json(hash)
    JSON.generate(hash)
  rescue StandardError => e
    ChatLogger.instance.error("JSON generation error: #{e.message}")
    "{}"
  end
end