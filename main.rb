# frozen_string_literal: true

require_relative "websocket_server"

# Entry point for the RealtimeChatApp.
# Executes the WebSocket server inside the EventMachine reactor.
if $PROGRAM_NAME == __FILE__
  start_server
end