defmodule HappyTour.LlmModel do
  def custom_chat_model() do
    # Implementation for custom OpenAI model
    LangChain.ChatModels.ChatOpenAI.new!(%{
      endpoint: System.fetch_env!("LLM_CUSTOM_ENDPOINT"),
      # endpoint: "http://100.89.17.121:1234/v1/chat/completions",
      model: System.fetch_env!("LLM_CUSTOM_MODEL"),
      # model: "google/gemma-3-27b",
      # model: "openai/gpt-oss-20b",
      stream: true,
      verbose: true,
      receive_timeout: 600_000
    })
  end

  def google_chat_model() do
    LangChain.ChatModels.ChatGoogleAI.new!(%{
      model: "gemini-2.5-pro",
      receive_timeout: 300_000
    })
  end

  def get_chat_model() do
    case System.get_env("LLM_MODEL", "custom") do
      "custom" ->
        custom_chat_model()

      "google" ->
        google_chat_model()
    end
  end
end
