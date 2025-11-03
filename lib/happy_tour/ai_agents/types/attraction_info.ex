defmodule HappyTour.AiAgents.Types.AttractionInfo do
  defstruct [:name, :location]

  use Ash.Type.NewType,
    subtype_of: :struct,
    constraints: [
      instance_of: __MODULE__,
      fields: [
        name: [type: :string, allow_nil?: false],
        location: [type: :string, allow_nil?: false]
      ]
    ]
end
