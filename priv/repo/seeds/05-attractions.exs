# Seed data for some sample attractions.

require Ash.Query
import Ecto.Query

data = HappyTour.Seeder.attractions()
names = Enum.map(data, & &1.name)

# Delete the existing records for the seed data transport
# This may be run before the `destroy` action is defined on the resource,
# so may need to use Ecto directly.
if Ash.Resource.Info.action(HappyTour.TourRoutes.Attraction, :destroy) do
  HappyTour.TourRoutes.Attraction
  |> Ash.Query.filter(name in ^names)
  |> Ash.bulk_destroy!(:destroy, %{}, strategy: :stream, authorize?: false)
else
  from(a in HappyTour.TourRoutes.Attraction, where: a.name in ^names)
  |> HappyTour.Repo.delete_all()
end

# And re-insert fresh copies of them
data
|> Ash.bulk_create!(HappyTour.TourRoutes.Attraction, :create, return_errors?: true, authorize?: false)
