use Namespace, Suppliers
use Namespace, Operations
use Namespace, AiAgents
use Namespace, TourMaker
use Namespace, TourRoutes

defmodule DevAgent do
  alias LangChain.Function
  alias LangChain.Message
  alias LangChain.Chains.LLMChain
  alias LangChain.ChatModels.ChatOpenAI
  alias LangChain.ChatModels.ChatOllamaAI
  alias LangChain.Utils.ChainResult

  def create_openai(url) when is_binary(url) do
    %{
      llm:
        ChatOpenAI.new!(%{
          endpoint: url,
          model: "google/gemma-3-27b",
          stream: true,
          verbose: true,
          receive_timeout: 600_000
        })
    }
    |> LLMChain.new!()
  end

  def create_ollama(url) when is_binary(url) do
    %{
      llm:
        ChatOllamaAI.new!(%{
          endpoint: url,
          model: "qwen3-coder:30b",
          receive_timeout: 600_000
        })
    }
    |> LLMChain.new!()
  end

  def get_url(:local) do
    "http://127.0.0.1:54549/v1/chat/completions"
  end

  def get_url(:remote_lms) do
    "http://100.89.17.121:1234/v1/chat/completions"
  end

  def get_url(:remote_ollama) do
    "http://100.89.17.121:11434/v1/chat/completions"
  end

  def default_lms do
    get_url(:remote_lms)
    |> create_openai()
  end

  def default_ollama do
    get_url(:remote_ollama)
    |> create_ollama()
  end

  def ask(chain, message) do
    {:ok, updated_chain} =
      chain
      |> LLMChain.add_message(Message.new_user!(message))
      |> LLMChain.run()

    updated_chain
  end

  def iex_chat(actor \\ nil) do
    default_lms()
    |> AshAi.iex_chat(actor: actor, otp_app: :happy_tour)
  end
end
