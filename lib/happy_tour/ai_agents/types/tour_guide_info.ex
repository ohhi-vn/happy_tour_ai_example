defmodule HappyTour.AiAgents.Types.TourGuideInfo do
  defstruct [:location, :days]

  use Ash.Type.NewType,
    subtype_of: :struct,
    constraints: [
      instance_of: __MODULE__,
      fields: [
        location: [type: :string, allow_nil?: false],
        days: [type: :integer, allow_nil?: false]
      ]
    ]
end
