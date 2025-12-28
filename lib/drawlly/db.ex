defmodule Drawlly.InMemoryDB do
  use Agent

  @list_word [
    "gajah",
    "pesawat",
    "bakso malang",
    "ayam",
    "kucing",
    "anjing",
    "mobil",
    "rumah",
    "pohon",
    "bunga"
  ]

  defmodule User do
    defstruct [:id, :username, score: 0, is_draw: false, is_guess: false]
  end

  def start_link(_opts \\ []) do
    Agent.start_link(fn -> %{players: [], current_drawer: nil, word: nil} end,
      name: __MODULE__
    )
  end

  def clear_user() do
    Agent.update(__MODULE__, fn _state ->
      %{players: [], current_drawer: nil, word: nil}
    end)

    :ok
  end

  def get_random_word() do
    Enum.random(@list_word)
  end

  def update_is_guess(client_id) do
    Agent.update(__MODULE__, fn state ->
      updated_players =
        Enum.map(state.players, fn player ->
          if player.id == client_id do
            %{player | is_guess: true}
          else
            player
          end
        end)

      %{state | players: updated_players}
    end)
  end

  def is_others_guess(client_id) do
    Agent.get(__MODULE__, fn state ->
      others_player = Enum.filter(state.players, fn p -> p.id != client_id end)

      res =
        Enum.all?(others_player, fn e ->
          e.is_guess == true
        end)

      res
    end)
  end

  def try_set_random_drawer() do
    Agent.get_and_update(__MODULE__, fn state ->
      if state.current_drawer != nil do
        # Already have a drawer
        drawer = Enum.find(state.players, fn p -> p.id == state.current_drawer end)
        {drawer, state}
      else
        case state.players do
          [] ->
            {nil, state}

          players ->
            # Use :atomics for thread-safe random selection if you're concerned
            # about multiple processes selecting at exactly the same time
            new_drawer = Enum.random(players)
            word = get_random_word()

            updated_players =
              Enum.map(players, fn player ->
                %{player | is_draw: player.id == new_drawer.id, is_guess: false}
              end)

            new_state = %{
              state
              | players: updated_players,
                current_drawer: new_drawer.id,
                word: word
            }

            {new_drawer, new_state}
        end
      end
    end)
  end

  # Select a random drawer from active players
  def select_random_drawer() do
    Agent.get(__MODULE__, fn state -> Enum.random(state.players) end)

    # Agent.update(__MODULE__, fn state ->
    #   case state.players do
    #     [] ->
    #       %{state | current_drawer: nil, word: nil}

    #     players ->
    #       # Select random player to be drawer
    #       new_drawer = Enum.random(players)

    #       # Mark selected player as drawer
    #       final_players =
    #         Enum.map(players, fn player ->
    #           if player.id == new_drawer.id do
    #             %{player | is_draw: true}
    #           else
    #             player
    #           end
    #         end)

    #       # Get a random word
    #       word = get_random_word()

    #       %{state | players: final_players, current_drawer: new_drawer.id, word: word}
    #   end
    # end)

    # # Return the selected drawer
    # get_current_drawer()
  end

  # Update drawer - Set a specific player as the drawer
  def update_drawer(client_id) do
    Agent.update(__MODULE__, fn state ->
      case state.players do
        [] ->
          %{state | current_drawer: nil, word: nil}

        players ->
          # Reset all players to not be drawer
          updated_players = Enum.map(players, fn player -> %{player | is_draw: false} end)

          # Mark the specified player as drawer
          final_players =
            Enum.map(updated_players, fn player ->
              if player.id == client_id do
                %{player | is_draw: true}
              else
                player
              end
            end)

          # Get the drawer player object
          new_drawer = Enum.find(final_players, fn p -> p.id == client_id end)

          # Get a random word (optional - you might want to remove this for modal selection)
          word = get_random_word()

          %{state | players: final_players, current_drawer: new_drawer.id, word: word}
      end
    end)

    # Return the updated drawer
    get_current_drawer()
  end

  # Get current drawer
  def get_current_drawer() do
    Agent.get(__MODULE__, fn state ->
      if state.current_drawer do
        Enum.find(state.players, fn player -> player.id == state.current_drawer end)
      else
        nil
      end
    end)
  end

  # Clear current drawer (use this when round ends)
  def clear_drawer() do
    Agent.update(__MODULE__, fn state ->
      # Reset all players to not be drawer
      updated_players =
        Enum.map(state.players, fn player ->
          %{player | is_draw: false}
        end)

      %{state | players: updated_players, current_drawer: nil, word: nil}
    end)
  end

  # Check if there's already a drawer
  def has_drawer?() do
    Agent.get(__MODULE__, fn state ->
      state.current_drawer != nil
    end)
  end

  def insert_user(client_id, name) do
    player = %User{id: client_id, username: name}

    Agent.update(__MODULE__, fn state ->
      # Check if user already exists
      existing_user = Enum.find(state.players, fn p -> p.id == client_id end)

      if existing_user do
        state
      else
        %{state | players: [player | state.players]}
      end
    end)

    player
  end

  def all_players() do
    Agent.get(__MODULE__, fn state -> state.players end)
  end

  def get_user_by_client_id(client_id) do
    Agent.get(__MODULE__, fn state ->
      Enum.find(state.players, fn e -> e.id == client_id end)
    end)
  end

  def count_players() do
    Agent.get(__MODULE__, fn state ->
      length(state.players)
    end)
  end

  # Get current word
  def get_current_word() do
    Agent.get(__MODULE__, fn state -> state.word end)
  end

  # Update user score
  def update_score(client_id, points) do
    Agent.update(__MODULE__, fn state ->
      updated_players =
        Enum.map(state.players, fn player ->
          if player.id == client_id do
            %{player | score: player.score + points}
          else
            player
          end
        end)

      %{state | players: updated_players}
    end)
  end
end
