defmodule HappyTour.AiAgents.Types.TransportInfo do
  defstruct [:pickup_airport, :routes]

  use Ash.Type.NewType,
    subtype_of: :struct,
    constraints: [
      instance_of: __MODULE__,
      fields: [
        pickup_airport: [type: :string, allow_nil?: false],
        routes: [type: {:array, :string}, allow_nil?: false]
      ]
    ]
end
