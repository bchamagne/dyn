defmodule Dyn.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {DynamicSupervisor, name: Dyn.Ring.VnodeSupervisor, strategy: :one_for_one},
      {Registry, keys: :unique, name: Dyn.Ring.VnodeRegistry},
      Dyn.Ring
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Dyn.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
