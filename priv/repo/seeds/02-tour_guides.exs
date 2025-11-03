# Seed data for some sample tour guides.

require Ash.Query
import Ecto.Query

data = HappyTour.Seeder.tour_guides()
names = Enum.map(data, & &1.name)

# Delete the existing records for the seed data tour guides
# This may be run before the `destroy` action is defined on the resource,
# so may need to use Ecto directly.
if Ash.Resource.Info.action(HappyTour.Suppliers.TourGuide, :destroy) do
  HappyTour.Suppliers.TourGuide
  |> Ash.Query.filter(name in ^names)
  |> Ash.bulk_destroy!(:destroy, %{}, strategy: :stream, authorize?: false)
else
  from(a in HappyTour.Suppliers.TourGuide, where: a.name in ^names)
  |> HappyTour.Repo.delete_all()
end

# And re-insert fresh copies of them
data
|> Ash.bulk_create!(HappyTour.Suppliers.TourGuide, :create, return_errors?: true, authorize?: false)
