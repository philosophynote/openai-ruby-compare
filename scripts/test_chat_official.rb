# scripts/test_chat_official.rb
# frozen_string_literal: true

require "openai"

api_key = ENV["OPENAI_API_KEY"] or abort "OPENAI_API_KEY is not set"

client = OpenAI::Client.new(
  api_key: api_key
)

response = client.responses.create(
  model: :"gpt-5.1",
  input: [
    {
      role: :user,
      content: "テストです。1行で自己紹介してください。"
    }
  ]
)

puts "レスポンス全体："
puts response.class
puts response.inspect

text = response.output.first.content.first.text

  puts "Response:"
  puts text
