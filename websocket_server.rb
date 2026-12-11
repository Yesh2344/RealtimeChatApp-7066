# frozen_string_literal: true

require "eventmachine"
require "faye/websocket"
require "rack"
require_relative "config"
require_relative "logger"
require_relative "message_handler"
require "set"

# A thin Rack application that upgrades HTTP requests to WebSocket.
class ChatWebSocketApp
  # @return [Set<Faye::WebSocket::RackAdapter>]
  attr_reader :connections

  def initialize
    @connections = Set.new
  end

  # Rack call interface.
  #
  # @param env [Hash] Rack environment
  # @return [Array] standard Rack response triple
  def call(env)
    if Faye::WebSocket.websocket?(env)
      ws = Faye::WebSocket.new(env, nil, ping: 15)

      ws.on :open do |_event|
        @connections << ws
        ChatLogger.instance.info("WebSocket opened (#{ws.object_id})")
      end

      ws.on :message do |event|
        MessageHandler.new(@connections).process(event.data, ws)
      end

      ws.on :close do |_event|
        @connections.delete(ws)
        ChatLogger.instance.info("WebSocket closed (#{ws.object_id})")
        ws = nil
      end

      # Return async Rack response
      ws.rack_response
    else
      # Simple HTTP fallback
      [200, { "Content-Type" => "text/plain" }, ["RealtimeChatApp WebSocket server"]]
    end
  rescue StandardError => e
    ChatLogger.instance.error("WebSocket error: #{e.message}")
    [500, { "Content-Type" => "text/plain" }, ["Internal Server Error"]]
  end
end

# Starts the EventMachine reactor with the Rack app.
def start_server
  app = ChatWebSocketApp.new

  EventMachine.run do
    ChatLogger.instance.info("Starting server on #{Config.host}:#{Config.port}")
    EventMachine.start_server(Config.host, Config.port, Rack::Handler::Thin, app) do |server|
      # No additional server configuration needed.
    end
  end
rescue Interrupt
  ChatLogger.instance.info("Shutting down server...")
  EventMachine.stop
end