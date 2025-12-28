defmodule DrawllyWeb.Router do
  use DrawllyWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DrawllyWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", DrawllyWeb do
    pipe_through :browser

    live "/", Live.Login, :login
    live "/game/:client_id", Live.Index, :home
  end

  # Other scopes may use custom stacks.
  # scope "/api", DrawllyWeb do
  #   pipe_through :api
  # end
end
