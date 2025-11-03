defmodule HappyTour.Seeder do
  @moduledoc """
  Seed data for the HappyTour application.
  """
  alias Ash.Resource.Verifiers.ValidateRelationshipAttributes
  alias Faker.Blockchain.Ethereum

  @spec tour_guides ::
          list(%{
            name: binary(),
            email: binary(),
            phone_number: binary(),
            location: binary(),
            trips:
              list(%{
                trip: binary(),
                price: integer(),
                description: binary()
              })
          })
  def tour_guides do
    [
      %{
        name: "Nguyen Van Anh",
        email: "anh.nguyen@example.local",
        phone_number: "+1234567890",
        location: "Hanoi",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "City tour in Hanoi, half-day"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Full day tour in Hanoi"
          },
          %{
            trip: "one-day",
            price: 200,
            description: "One day tour"
          }
        ]
      },
      %{
        name: "Pham Van Tam",
        email: "tam.pham@example.local",
        phone_number: "+9876543210",
        location: "Hanoi",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "Half day tour in center of Hanoi"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Full day tour in Hanoi"
          },
          %{
            trip: "one-day",
            price: 300,
            description: "One day tour"
          }
        ]
      },
      %{
        name: "Nguyen Tuyet Voi",
        email: "voi.nguyen@example.local",
        phone_number: "+9876543212",
        location: "Halong",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "Half day tour in Halong city"
          },
          %{
            trip: "full-day-city",
            price: 200,
            description: "A full day tour in Halong city"
          },
          %{
            trip: "full-day",
            price: 300,
            description: "A full day in Vietnam"
          }
        ]
      },
      %{
        name: "Nguyen Van Lich",
        email: "lich.nguyen@example.local",
        phone_number: "+9876543213",
        location: "Hanoi",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "Half day tour in Hanoi city"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "A full day tour in Hanoi city"
          },
          %{
            trip: "airport",
            price: 200,
            description: "Airport pickup and drop"
          }
        ]
      },
      %{
        name: "Huynh Tan Tai",
        email: "tai.huynh@example.local",
        phone_number: "+9876543214",
        location: "ho chi minh",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "half-day tour in Ho Chi Minh city"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "full-day tour in Ho Chi Minh city"
          },
          %{
            trip: "one-day",
            price: 200,
            description: "one-day tour in Vietnam"
          }
        ]
      },
      %{
        name: "Vo Thanh",
        email: "thanh.vo@example.local",
        phone_number: "+9876543215",
        location: "Hanoi",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "City tour, half-day"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Full day tour in Ho Chi Minh city"
          }
        ]
      },
      %{
        name: "Vo Thi Thu",
        email: "thu.vo@example.local",
        phone_number: "+9876543217",
        location: "Hanoi",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "City tour, half-day"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Full day tour in city"
          }
        ]
      },
      %{
        name: "Hoang Van Tam",
        email: "tam.hoang@example.local",
        phone_number: "+9876543218",
        location: "ho chi minh",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "City tour, half day"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Full day tour in city"
          },
          %{
            trip: "one-day",
            price: 200,
            description: "One day tour in city"
          }
        ]
      },
      %{
        name: "Vo Hoang",
        email: "hoang.vo@example.local",
        phone_number: "+9876543220",
        location: "ho chi minh",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "Half day tour in city"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Full day tour in city"
          }
        ]
      },
      %{
        name: "Nguyen Thi Anh",
        email: "anh.nguyenthi@example.local",
        phone_number: "+9876543221",
        location: "Da Nang",
        trips: [
          %{
            trip: "half-day",
            price: 100,
            description: "City tour"
          },
          %{
            trip: "full-day",
            price: 200,
            description: "Around Da Nang and Hoi An"
          }
        ]
      }
    ]
  end

  @spec hotels ::
          list(%{
            name: binary(),
            location: binary(),
            hotel_rooms:
              list(%{
                room_type: binary(),
                price_per_room: integer(),
                description: binary(),
                beds_per_room: integer(),
                number_of_rooms: integer()
              })
          })
  def hotels do
    [
      %{
        name: "Golden Hotel",
        location: "Hanoi",
        rank: 3,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_500_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "no window room",
            description: "best for money",
            price_per_room: 1_000_000,
            beds_per_room: 1,
            number_of_rooms: 5
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 2_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_200_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "City view room",
            description: "best for chill",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 800_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Hanoi Maison",
        location: "Hanoi",
        rank: 5,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for money",
            price_per_room: 3_000_000,
            beds_per_room: 10,
            number_of_rooms: 10
          },
          %{
            room_type: "PM room",
            description: "best for money",
            price_per_room: 20_000_000,
            beds_per_room: 2,
            number_of_rooms: 1
          },
          %{
            room_type: "windows room",
            description: "best for money",
            price_per_room: 5_000_000,
            beds_per_room: 10,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for money",
            price_per_room: 2_500_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "City view room",
            description: "best for money",
            price_per_room: 5_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 2_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Hanoi Center",
        location: "Hanoi",
        rank: 4,
        hotel_rooms: [
          %{
            room_type: "City view room",
            description: "best for money",
            price_per_room: 3_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 2_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for money",
            price_per_room: 1_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for money",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "no view room",
            description: "best for money",
            price_per_room: 800_000,
            beds_per_room: 2,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Country Hotel",
        location: "Hanoi",
        rank: 3,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 1_500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Halong Center",
        location: "Halong",
        rank: 3,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_500_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "no window room",
            description: "best for money",
            price_per_room: 1_000_000,
            beds_per_room: 1,
            number_of_rooms: 5
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 2_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_200_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "City view room",
            description: "best for chill",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 800_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Halong Luxury",
        location: "Halong",
        rank: 5,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for money",
            price_per_room: 3_000_000,
            beds_per_room: 10,
            number_of_rooms: 10
          },
          %{
            room_type: "PM room",
            description: "best for money",
            price_per_room: 20_000_000,
            beds_per_room: 2,
            number_of_rooms: 1
          },
          %{
            room_type: "windows room",
            description: "best for money",
            price_per_room: 5_000_000,
            beds_per_room: 10,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for money",
            price_per_room: 2_500_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "City view room",
            description: "best for money",
            price_per_room: 5_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 2_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Holiday InOut Hotel",
        location: "Halong",
        rank: 4,
        hotel_rooms: [
          %{
            room_type: "City view room",
            description: "best for money",
            price_per_room: 3_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 2_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for money",
            price_per_room: 1_000_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for money",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "no view room",
            description: "best for money",
            price_per_room: 800_000,
            beds_per_room: 2,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Top Hill Hotel",
        location: "Halong",
        rank: 3,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 1_500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Saigon Center",
        location: "ho chi minh",
        rank: 3,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 1_500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Phu My Hotel",
        location: "ho chi minh",
        rank: 4,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 1_500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      },
      %{
        name: "Danang Hotel",
        location: "Da Nang",
        rank: 3,
        hotel_rooms: [
          %{
            room_type: "Common room",
            description: "best for couples",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "windows room",
            description: "best for families",
            price_per_room: 1_500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          },
          %{
            room_type: "backside room",
            description: "best for families",
            price_per_room: 1_000_000,
            beds_per_room: 2,
            number_of_rooms: 10
          },
          %{
            room_type: "economy room",
            description: "best for money",
            price_per_room: 500_000,
            beds_per_room: 1,
            number_of_rooms: 10
          }
        ]
      }
    ]
  end

  @spec restaurants ::
          list(%{
            name: binary(),
            location: binary(),
            seats: integer(),
            price: integer()
          })
  def restaurants do
    [
      %{
        name: "Must Try Restaurant",
        location: "hanoi",
        seats: 50,
        average_price: 100_000
      },
      %{
        name: "Vietnam Cuisine",
        location: "hanoi",
        seats: 300,
        average_price: 80_000
      },
      %{
        name: "Local Food Restaurant",
        location: "hanoi",
        seats: 100,
        average_price: 120_000
      },
      %{
        name: "Halong Food",
        location: "Ha Long",
        seats: 50,
        average_price: 60_000
      },
      %{
        name: "SeaFood Restaurant",
        location: "Ha Long",
        seats: 60,
        average_price: 150_000
      },
      %{
        name: "Saigon Food",
        location: "ho chi minh",
        seats: 200,
        average_price: 140_000
      },
      %{
        name: "Saigon Street Food",
        location: "ho chi minh",
        seats: 200,
        average_price: 100_000
      },
      %{
        name: "Saigon Top View Food",
        location: "ho chi minh",
        seats: 200,
        average_price: 500_000
      },
      %{
        name: "Danang Food",
        location: "Da Nang",
        seats: 100,
        average_price: 120_000
      },
      %{
        name: "Hoi An Food",
        location: "Da Nang",
        seats: 100,
        average_price: 140_000
      }
    ]
  end

  @spec transports ::
          list(%{
            name: binary(),
            location: binary(),
            number_of_seats: integer(),
            transport_routes:
              list(%{
                price: integer(),
                description: binary(),
                route: string()
              })
          })
  def transports do
    [
      %{
        name: "5 Seats Car",
        location: "Hanoi",
        number_of_seats: 5,
        transport_routes: [
          %{
            price: 3_000_000,
            route: "Hanoi - Haiphong",
            description: "Common route"
          },
          %{
            price: 4_000_000,
            route: "Hanoi - Halong",
            description: "Common route"
          },
          %{
            price: 2_000_000,
            route: "Hanoi - City",
            description: "Common route"
          },
          %{
            price: 1_500_000,
            route: "Hanoi - airport",
            description: "collect guests from airport"
          }
        ]
      },
      %{
        name: "16 Seats Car",
        location: "Hanoi",
        number_of_seats: 16,
        transport_routes: [
          %{
            price: 5_000_000,
            route: "Hanoi - Haiphong",
            description: "Common route"
          },
          %{
            price: 6_000_000,
            route: "Hanoi - Halong",
            description: "Common route"
          },
          %{
            price: 3_000_000,
            route: "Hanoi - City",
            description: "Common route"
          },
          %{
            price: 2_000_000,
            route: "Hanoi - airport",
            description: "collect guests from airport"
          }
        ]
      },
      %{
        name: "45 Seats Car",
        location: "Hanoi",
        number_of_seats: 45,
        transport_routes: [
          %{
            price: 15_000_000,
            route: "Hanoi - Haiphong",
            description: "Common route"
          },
          %{
            price: 16_000_000,
            route: "Hanoi - Halong",
            description: "Common route"
          },
          %{
            price: 13_000_000,
            route: "Hanoi - City",
            description: "Common route"
          },
          %{
            price: 12_000_000,
            route: "Hanoi - airport",
            description: "collect guests from airport"
          }
        ]
      },
      %{
        name: "35 Seats Sleeper Car",
        location: "Hanoi",
        number_of_seats: 35,
        transport_routes: [
          %{
            price: 15_000_000,
            route: "Hanoi - Haiphong",
            description: "Common route"
          },
          %{
            price: 16_000_000,
            route: "Hanoi - Halong",
            description: "Common route"
          },
          %{
            price: 13_000_000,
            route: "Hanoi - City",
            description: "Common route"
          },
          %{
            price: 12_000_000,
            route: "Hanoi - airport",
            description: "collect guests from airport"
          }
        ]
      }
    ]
  end

  @spec attractions ::
          list(%{
            name: binary(),
            description: binary(),
            location: binary(),
            price: integer()
          })
  def attractions do
    [
      %{
        name: "Hanoi Tower",
        location: "Hanoi",
        description: "Iconic landmark",
        price: 100_000
      },
      %{
        name: "Ho Chi Minh Mausoleum",
        location: "Hanoi",
        description: "Mausoleum of the founder of Vietnam",
        price: 150_000
      },
      %{
        name: "Hanoi Old Quarter",
        location: "Hanoi",
        description: "Historical district",
        price: 0
      },
      %{
        name: "Vietnam Museum of Ethnology",
        location: "Hanoi",
        description: "Museum of multi regions of Vietnam",
        price: 150_000
      },
      %{
        name: "History Museum",
        location: "Hanoi",
        description: "For people love to see how Vietnam fighting",
        price: 150_000
      },
      %{
        name: "Dong Xuan Market",
        location: "Hanoi",
        description: "Famous market in Hanoi",
        price: 0
      },
      %{
        name: "Ha Dong silk market",
        location: "Hanoi",
        description: "Famous market in Hanoi",
        price: 0
      },
      %{
        name: "Hoan Kiem Lake",
        location: "Hanoi",
        description: "Famous lake in Hanoi",
        price: 0
      },
      %{
        name: "Bason Bridge",
        location: "ho chi minh",
        description: "View Bach Dang and Bason",
        price: 0
      },
      %{
        name: "Thao Cam Vien",
        location: "ho chi minh",
        description: "Zoo",
        price: 50_000
      },
      %{
        name: "Cu Chi Tunnels",
        location: "ho chi minh",
        description: "History place to learn about the war",
        price: 150_000
      },
      %{
        name: "History Museum of Ho Chi Minh City",
        location: "Ho Chi Minh City",
        description: "War museum",
        price: 50_000
      },
      %{
        name: "Suoi Tien",
        location: "Ho Chi Minh City",
        description: "Visit Suoi Tien",
        price: 250_000
      },
      %{
        name: "Ha Long Bay",
        location: "Halong",
        description: "Visit Ha Long Bay",
        price: 1_000_000
      },
      %{
        name: "Ha Long Bay One Night",
        location: "Halong",
        description: "Visit Ha Long Bay and stay a night on board",
        price: 3_000_000
      },
      %{
        name: "Ha Long City",
        location: "Halong",
        description: "Visit Ha Long Bay and stay a night on board",
        price: 300_000
      },
      %{
        name: "Van Don",
        location: "Halong",
        description: "Visit Van Don in a day, start from Ha Long",
        price: 1_500_000
      },
      %{
        name: "Hoi An City",
        location: "Danang",
        description: "Visit Hoi An City",
        price: 500_000
      },
      %{
        name: "Hai Van Pass",
        location: "Danang",
        description: "Visit Hai Van Pass",
        price: 0
      },
      %{
        name: "Ba Na Hills",
        location: "Danang",
        description: "Visit Ba Na Hills",
        price: 500_000
      },
      %{
        name: "Son Tra Peninsula",
        location: "Danang",
        description: "Visit Son Tra Peninsula",
        price: 0
      },
      %{
        name: "Linh Ung Pagoda",
        location: "Danang",
        description: "Visit Linh Ung Pagoda",
        price: 0
      }
    ]
  end
end
