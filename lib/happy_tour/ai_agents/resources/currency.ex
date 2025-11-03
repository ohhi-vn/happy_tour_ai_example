defmodule HappyTour.AiAgents.Currencies do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.AiAgents,
    extensions: [AshAi],
    data_layer: :embedded

  actions do
    action :convert_to_usd, :decimal do
      description "converts a value from vietnam dong to usd"
      argument :to_convert, :integer, allow_nil?: false

      run fn input, _ ->
        {:ok, input.arguments.to_convert / 27_000}
      end
    end

    action :convert_to_vnd, :decimal do
      description "converts a value from vietnam dong to usd"
      argument :to_convert, :integer, allow_nil?: false

      run fn input, _ ->
        {:ok, input.arguments.to_convert * 27_000}
      end
    end
  end
end
