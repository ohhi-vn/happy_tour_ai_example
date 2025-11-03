defmodule HappyTourWeb.AiAgents.RequestLive do
  use HappyTourWeb, :live_view

  use Namespace, AiAgents
  use Namespace, TourMaker

  require Logger

  def mount(_params, _session, socket) do
    form =
      AiAgents.form_to_create_tour_request()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Tour")
      |> assign(:extracted_data, %{})
      |> assign(:suppliers, %{})
      |> assign(:total_cost, nil)
      |> assign(:processing, false)

    {:ok, socket}
  end

  def handle_event("collect_suppliers", _, socket) do
    tour_request = socket.assigns.tour_request
    extracted_data = socket.assigns.extracted_data

    collect_suppliers(tour_request, extracted_data)

    socket =
      socket
      |> put_flash(:info, "Collecting suppliers for tour #{tour_request.title}")
      |> assign(:suppliers, %{})
      |> assign(:total_cost, nil)

    {:noreply, socket}
  end

  def handle_event("estimate_cost", _, socket) do
    tour_request = socket.assigns.tour_request
    suppliers = socket.assigns.suppliers
    requirements = socket.assigns.extracted_data

    estimate_cost(tour_request, suppliers, requirements)

    socket =
      socket
      |> put_flash(:info, "Estimate tour #{tour_request.title}")
      |> assign(:total_cost, nil)

    {:noreply, socket}
  end

  def handle_event("validate", %{"form" => form_data}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.validate(form, form_data)
      end)

    {:noreply, socket}
  end

  def handle_event("save", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.form, params: form_data) do
      {:ok, tour_request} ->
        extract_info(tour_request)

        socket =
          socket
          |> put_flash(:info, "Tour Request #{tour_request.title} in extracting...")
          |> assign(:extracted_data, %{})
          |> assign(:processing, true)
          |> assign(:tour_request, tour_request)

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save tour request data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save tour request data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end

  def handle_info({:processed, result}, socket) do
    tour_request = socket.assigns.tour_request

    Logger.info("Tour request processed: #{tour_request.title}")

    socket =
      socket
      |> put_flash(:info, "Tour Request #{tour_request.title} extract data successfully")
      |> assign(:extracted_data, result)
      |> assign(:processing, false)
      |> assign(:tour_request, tour_request)

    {:noreply, socket}
  end

  def handle_info({:error, error}, socket) do
    tour_request = socket.assigns.tour_request

    Logger.error("Tour request processing failed: #{tour_request.title}, #{inspect(error)}")

    socket =
      socket
      |> put_flash(:error, "Tour Request #{tour_request.title} processing failed")
      |> assign(:processing, false)

    {:noreply, socket}
  end

  def handle_info({:estimate_done, result}, socket) do
    tour_request = socket.assigns.tour_request
    Logger.info("Tour request processed: #{tour_request.title}")

    socket =
      socket
      |> put_flash(:info, "Estimate cost for #{tour_request.title} successfully")
      |> assign(:processing, false)
      |> assign(:total_cost, result)

    {:noreply, socket}
  end

  def handle_info({:estimate_error, error}, socket) do
    tour_request = socket.assigns.tour_request

    Logger.error("Estimate cost for #{tour_request.title} failed: #{inspect(error)}")

    socket =
      socket
      |> put_flash(:error, "Estimate cost for #{tour_request.title} failed")
      |> assign(:processing, false)
      |> assign(:total_cost, nil)

    {:noreply, socket}
  end

  def handle_info({:suppliers_done, result}, socket) do
    tour_request = socket.assigns.tour_request
    Logger.info("Tour request processed: #{tour_request.title}")

    socket =
      socket
      |> put_flash(:info, "Collect suppliers for #{tour_request.title} successfully")
      |> assign(:suppliers, result)
      |> assign(:processing, false)

    {:noreply, socket}
  end

  def handle_info({:suppliers_error, error}, socket) do
    tour_request = socket.assigns.tour_request

    Logger.error("Collect suppliers failed: #{tour_request.title}, #{inspect(error)}")

    socket =
      socket
      |> put_flash(:error, "Collect #{tour_request.title} suppliers failed")
      |> assign(:processing, false)

    {:noreply, socket}
  end

  defp extract_info(tour_request) do
    # Implement processing logic here
    Logger.info("Processing tour request: #{tour_request.title}")
    receiver = self()

    spawn(fn ->
      case AiAgents.extract_all_info(tour_request.requirement) do
        {:ok, result} ->
          send(receiver, {:processed, result})

        {:error, error} ->
          send(receiver, {:error, error})
      end
    end)
  end

  defp estimate_cost(tour_request, tour_info, requirements) when is_map(tour_info) do
    # Implement processing logic here
    Logger.info("Estimating tour request: #{tour_request.title}")
    receiver = self()

    arguments = Map.put(tour_info, :requirements, requirements)

    spawn(fn ->
      case Reactor.run(TourMaker.Estimator, arguments) do
        {:ok, result} ->
          send(receiver, {:estimate_done, result.total_cost})

        {:error, error} ->
          send(receiver, {:estimate_error, error})
      end
    end)
  end

  defp collect_suppliers(tour_request, tour_info) when is_map(tour_info) do
    # Implement processing logic here
    Logger.info("Collecting suppliers for tour request: #{tour_request.title}")
    receiver = self()

    default = %{
      hotel_requirements: %{},
      transport_requirements: %{routes: []},
      tour_guide_requirements: %{trips: []}
    }

    arguments =
      Enum.reduce(
        tour_info,
        default,
        fn {key, value}, acc ->
          case key do
            :transport ->
              routes =
                if value.pickup_airport == "yes" || value.pickup_airport == "airport" do
                  ["airport" | value.routes]
                else
                  value.routes
                end

              acc
              |> Map.put(:transport_requirements, %{routes: routes})

            :hotel ->
              data = %{}

              data =
                if Map.has_key?(value, :rank) do
                  Map.put(data, :rank, value.rank)
                else
                  data
                end

              data =
                if Map.has_key?(value, :location) do
                  Map.put(data, :location, value.location)
                else
                  data
                end

              data =
                if Map.has_key?(value, :name) do
                  Map.put(data, :hotel_name, value.name)
                else
                  data
                end

              Map.put(acc, :hotel_requirements, data)

            :tour_guide ->
              Map.put(acc, :tour_guide_requirements, %{location: value.location})

            _ ->
              acc
          end
        end
      )

    spawn(fn ->
      case Reactor.run(TourMaker.SuppliersCollector, arguments) do
        {:ok, result} ->
          Logger.debug("Suppliers are collected for request #{tour_request.title}")
          send(receiver, {:suppliers_done, result})

        {:error, error} ->
          Logger.error("Collect suppliers failed: #{tour_request.title}, #{inspect(error)}")
          send(receiver, {:suppliers_error, error})
      end
    end)
  end
end
