defmodule HappyTourWeb.TourRoutes.Attraction.ListLive do
  use HappyTourWeb, :live_view

  require Logger

  use Namespace, TourRoutes

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:page_title, "Attraction List")

    {:ok, socket}
  end

  def handle_params(params, _url, socket) do
    sort_by = Map.get(params, "sort_by") |> validate_sort_by()
    query_text = Map.get(params, "q", "")
    page_params = AshPhoenix.LiveView.page_from_params(params, 12)

    page =
      TourRoutes.search_attractions!(query_text,
        page: page_params,
        query: [sort_input: sort_by]
      )

    socket =
      socket
      |> assign(:sort_by, sort_by)
      |> assign(:query_text, query_text)
      |> assign(:page_params, page_params)
      |> assign(:page, page)

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app {assigns}>
      <.header responsive={false}>
        <.h1>Attractions</.h1>
        <:action><.sort_changer selected={@sort_by} /></:action>
        <:action>
          <.search_box
            query={@query_text}
            method="get"
            data-role="attraction-search"
            phx-submit="search"
          />
        </:action>
      </.header>

      <div :if={@page.results == []} class="p-8 text-center">
        <.icon name="hero-face-frown" class="w-32 h-32 bg-gray-300" />
        <br /> No attraction data to display!
      </div>

      <ul class="gap-6 lg:gap-12 grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4">
        <li :for={attraction <- @page.results}>
          <.attraction_card attraction={attraction} />
        </li>
      </ul>

      <.pagination_links page={@page} query_text={@query_text} sort_by={@sort_by} />
    </Layouts.app>
    """
  end

  def attraction_card(assigns) do
    ~H"""
    <div id={"attraction-#{@attraction.id}"} data-role="attraction-card" class="card w-60 bg-base-100 card-lg shadow-md">
      <div class="card-body">
        <h2 class="card-title">
        <.link
          navigate={~p"/tours/attractions/update/#{@attraction.id}"}

          class="text-lg font-semibold"
          data-role="attraction-name"
        >
          {@attraction.name}
        </.link>
        </h2>
        <p>Location: {@attraction.location}</p>
        <p>Price: {@attraction.price}</p>
        <p>Description:</p>
        <pre>{@attraction.description}</pre>

        <div class="justify-end card-actions">
          <button   kind="error"
          inverse
          data-confirm={"Are you sure you want to delete #{@attraction.name}?"}
          phx-click="destroy-attraction"
          phx-value-id={@attraction.id} class="btn btn-primary">Remove</button>
        </div>
      </div>
    </div>
    """
  end

  def pagination_links(assigns) do
    ~H"""
    <div
      :if={
        AshPhoenix.LiveView.prev_page?(@page) ||
          AshPhoenix.LiveView.next_page?(@page)
      }
      class="flex justify-center pt-8 space-x-4"
    >
      <.button_link
        data-role="previous-page"
        kind="primary"
        inverse
        patch={~p"/tours/attractions/list?#{query_string(@page, @query_text, @sort_by, "prev")}"}
        disabled={!AshPhoenix.LiveView.prev_page?(@page)}
      >
        « Previous
      </.button_link>
      <.button_link
        data-role="next-page"
        kind="primary"
        inverse
        patch={~p"/tours/attractions/list?#{query_string(@page, @query_text, @sort_by, "next")}"}
        disabled={!AshPhoenix.LiveView.next_page?(@page)}
      >
        Next »
      </.button_link>
    </div>
    """
  end

  attr :query, :string, default: ""
  attr :rest, :global, include: ~w(method action phx-submit data-role)
  slot :inner_block, required: false

  def search_box(assigns) do
    ~H"""
    <form class="relative w-fit inline-block" {@rest}>
      <.icon name="hero-magnifying-glass" class="w-4 h-4 m-2 ml-3 mt-4 absolute bg-gray-400" />
      <label for="search-text" class="hidden">Search</label>
      <.input
        class="!rounded-full p-1 pl-8 !w-32 sm:!w-48"
        name="query"
        id="search-text"
        value={@query}
      />
      {render_slot(@inner_block)}
    </form>
    """
  end

  def query_string(page, query_text, sort_by, which) do
    case AshPhoenix.LiveView.page_link_params(page, which) do
      :invalid -> []
      list -> list
    end
    |> Keyword.put(:q, query_text)
    |> Keyword.put(:sort_by, sort_by)
    |> remove_empty()
  end

  def sort_changer(assigns) do
    assigns = assign(assigns, :options, sort_options())

    ~H"""
    <form data-role="transport-sort" class="hidden sm:inline" phx-change="change-sort">
      <.input
        label="sort by:"
        type="select"
        id="sort_by"
        name="sort_by"
        options={@options}
        value={@selected}
        class="px-2 py-0.5 !w-fit !inline-block pr-8 text-sm"
        container_class="!inline-block"
      />
    </form>
    """
  end

  defp sort_options do
    [
      {"name", "name"},
      {"total_beds", "-total_beds"}
    ]
  end

  def validate_sort_by(key) do
    valid_keys = Enum.map(sort_options(), &elem(&1, 1))

    if key in valid_keys do
      key
    else
      List.first(valid_keys)
    end
  end

  defp remove_empty(params) do
    Enum.filter(params, fn {_key, val} -> val != "" end)
  end

  def handle_event("change-sort", %{"sort_by" => sort_by}, socket) do
    params = remove_empty(%{q: socket.assigns.query_text, sort_by: sort_by})
    {:noreply, push_patch(socket, to: ~p"/?#{params}")}
  end

  def handle_event("search", %{"query" => query}, socket) do
    params = remove_empty(%{q: query, sort_by: socket.assigns.sort_by})
    {:noreply, push_patch(socket, to: ~p"/?#{params}")}
  end

  def handle_event("destroy-attraction", %{"id" => id} = _params, socket) do
    case TourRoutes.destroy_attraction(id) do
      :ok ->
        page =
          TourRoutes.search_attractions!(socket.assigns.query_text,
            page: socket.assigns.page_params,
            query: [sort_input: socket.assigns.sort_by]
          )

        socket =
          socket
          |> put_flash(:info, "Attraction deleted successfully")
          |> assign(:page, page)

        {:noreply, socket}

      {:error, error} ->
        Logger.info("Could not delete attraction '#{id}': #{inspect(error)}")

        socket =
          socket
          |> put_flash(:error, "Could not delete attraction")

        {:noreply, socket}
    end
  end
end
