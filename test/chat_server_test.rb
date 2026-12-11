# frozen_string_literal: true

require "minitest/autorun"
require "set"
require_relative "../message_handler"
require_relative "../utils"

# Mock WebSocket to capture sent messages.
class MockWebSocket
  attr_reader :sent_messages

  def initialize
    @sent_messages = []
  end

  def send(msg)
    @sent_messages << msg
  end
end

class MessageHandlerTest < Minitest::Test
  def setup
    @ws1 = MockWebSocket.new
    @ws2 = MockWebSocket.new
    @connections = Set.new([@ws1, @ws2])
    @handler = MessageHandler.new(@connections)
  end

  def test_valid_message_is_broadcast_to_all_except_sender
    payload = { type: "message", user: "alice", body: "Hello" }
    raw = Utils.to_json(payload)

    @handler.process(raw, @ws1)

    # ws1 should not receive its own message
    assert_empty @ws1.sent_messages

    # ws2 should receive the broadcast
    refute_empty @ws2.sent_messages
    received = Utils.parse_json(@ws2.sent_messages.first)
    assert_equal payload[:user], received[:user]
    assert_equal payload[:body], received[:body]
  end

  def test_invalid_json_is_ignored
    @handler.process("not a json", @ws1)
    assert_empty @ws1.sent_messages
    assert_empty @ws2.sent_messages
  end

  def test_invalid_message_type_is_ignored
    payload = { type: "unknown", user: "bob", body: "Hi" }
    raw = Utils.to_json(payload)

    @handler.process(raw, @ws1)
    assert_empty @ws1.sent_messages
    assert_empty @ws2.sent_messages
  end
# left a breadcrumb
end