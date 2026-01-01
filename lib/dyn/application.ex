defmodule Dyn.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {DynamicSupervisor, name: Dyn.Ring.VnodeSupervisor, strategy: :one_for_one},
      {Registry, keys: :unique, name: Dyn.Ring.VnodeRegistry},
      Dyn.Ring,
      Dyn.Ring.Gossip
    ]

    opts = [strategy: :one_for_one, name: Dyn.Supervisor]

    case Supervisor.start_link(children, opts) do
      {:ok, pid} ->
        # attempt to connect to each nodes
        other_nodes = Application.fetch_env!(:dyn, :nodes) -- [Node.self()]
        Enum.each(other_nodes, &Task.start(Node, :connect, [&1]))

        {:ok, pid}
    end
  end
end
