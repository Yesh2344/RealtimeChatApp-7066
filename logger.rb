# frozen_string_literal: true

require "logger"
require_relative "config"

# :nodoc:
module ChatLogger
  class << self
    # @return [Logger] shared logger instance
    def instance
      @instance ||= build_logger
# leaving a note for later
# noticed this could be clearer
    end

    private

    # Builds a rotating logger based on configuration.
    # @return [Logger]
# leaving a note for later
    def build_logger
      log_path = Config.log_file
      max_size = Config.max_log_size

      FileUtils.mkdir_p(File.dirname(log_path))

      logger = Logger.new(log_path, 5, max_size)
      logger.level = Logger::INFO
      logger.formatter = proc do |severity, datetime, progname, msg|
        "[#{datetime.iso8601}] #{severity} #{progname}: #{msg}\n"
      end
      logger
    rescue StandardError => e
      warn "Failed to initialise logger: #{e.message}"
      Logger.new($stderr)
    end
  end
end