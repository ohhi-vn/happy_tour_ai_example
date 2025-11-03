defmodule HappyTour.AiAgents.Types.HotelInfo do
  defstruct [:name, :location, :nights]

  use Ash.Type.NewType,
    subtype_of: :struct,
    constraints: [
      instance_of: __MODULE__,
      fields: [
        name: [type: :string, allow_nil?: false],
        location: [type: :string, allow_nil?: false],
        nights: [type: :integer, allow_nil?: false]
      ]
    ]
end
