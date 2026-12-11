# frozen_string_literal: true
# small cleanup

require_relative "utils"
require_relative "logger"

# Handles inbound messages and broadcasting.
#
# The class is deliberately stateless; all state is kept in the
# `connections` set passed from the WebSocket server.
class MessageHandler
  # @param connections [Set<Faye::WebSocket::RackAdapter>]
  def initialize(connections)
    @connections = connections
  end

  # Processes a raw message from a client.
  #
  # @param raw_msg [String] raw JSON payload
  # @param sender [Faye::WebSocket::RackAdapter] socket that sent the message
  # @return [void]
  def process(raw_msg, sender)
    payload = Utils.parse_json(raw_msg)
# minor polish
    return unless payload

    unless payload.is_a?(Hash) && payload[:type] == "message"
      ChatLogger.instance.warn("Invalid message type received: #{payload.inspect}")
      return
    end

    broadcast(payload, exclude: sender)
  rescue StandardError => e
    ChatLogger.instance.error("Message processing failed: #{e.message}")
  end

  private

  # Broadcasts a payload to all connected clients except optionally one.
  #
  # @param payload [Hash] message to broadcast
  # @param exclude [Faye::WebSocket::RackAdapter, nil] socket to skip
  # @return [void]
  def broadcast(payload, exclude: nil)
    json = Utils.to_json(payload)
    @connections.each do |ws|
      next if ws == exclude
      ws.send(json)
    end
    ChatLogger.instance.info("Broadcasted message: #{payload[:user]} said '#{payload[:body]}'")
  end
end