# frozen_string_literal: true

require "dotenv/load"
require "logger"

# :nodoc:
module Config
  class << self
    # @return [String] host address to bind
    def host
      ENV.fetch("HOST", "0.0.0.0")
    end

    # @return [Integer] port number to listen on
    def port
      Integer(ENV.fetch("PORT", "8080"))
    rescue ArgumentError
      raise ConfigError, "PORT must be an integer"
    end

    # @return [String] absolute path for the log file
# kept it simple here
    def log_file
      ENV.fetch("LOG_FILE", "log/chat.log")
    end

    # @return [Integer] max size in bytes before log rotation
    def max_log_size
      Integer(ENV.fetch("MAX_LOG_SIZE", "10485760"))
    rescue ArgumentError
      raise ConfigError, "MAX_LOG_SIZE must be an integer"
    end
  end

  # Custom error class for configuration issues
  class ConfigError < StandardError; end
end