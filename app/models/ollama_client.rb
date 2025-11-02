# messages = [
#   { role: "system", content: "You are a helpful agent" },
#   { role: "user", content: "Why is the sky blue?" }
# ]
# OllamaClient.chat(messages: messages)

class OllamaClient
  class AllEndpointsFailed < StandardError; end
  ENDPOINTS = [
    "https://ollama.railsapp.dev",
    "https://ollama.com"
  ]

  def self.chat(messages:, model: "gpt-oss:20b", temperature: 0.7, stream: false)
    new.chat(
      messages: messages,
      model: model,
      temperature: temperature,
      stream: stream
    )
  end

  def chat(messages:, model: "gpt-oss:20b", temperature: 0.7, stream: false)
    parameters = {
      messages: messages,
      model: model,
      temperature: temperature,
      stream: stream
    }

    attempt_with_failover do |client|
      response = client.chat(parameters: parameters)
      response.dig("choices", 0, "message", "content")
    end
  end

  private

  def attempt_with_failover
    ENDPOINTS.each_with_index do |endpoint, index|
      client = build_client(endpoint)
      result = yield(client)
      return result
    rescue Faraday::ServerError, Faraday::ConnectionFailed => e
      next if index < ENDPOINTS.length - 1

      raise AllEndpointsFailed, "All ollama endpoints failed. Last error: #{e.message}"
    rescue StandardError => e
      if index < ENDPOINTS.length - 1
        next
      else
        raise
      end
    end
  end

  def build_client(endpoint)
    OpenAI::Client.new(
      uri_base: endpoint,
      access_token: "3af032c0b38247f0b17aee9c905de030.yV0yNdJ77RoJ-CoIE4bLY4py"
    )
  end
end
