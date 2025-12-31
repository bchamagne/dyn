defmodule Dyn.Ring.Vnode do
  use Agent

  require Logger

  def start_link(opts) do
    Agent.start_link(fn -> %{} end, opts)
  end

  def get(vnode_idx, key) when is_binary(key) do
    maybe_spawn(vnode_idx)

    Logger.info(
      "Reading key: #{key} (vnode: #{vnode_idx}, node: #{inspect(node())}, pid: #{inspect(self())})"
    )

    Agent.get(via(vnode_idx), &Map.get(&1, key))
  end

  def put(vnode_idx, key, value) when is_binary(key) do
    maybe_spawn(vnode_idx)

    Logger.info(
      "Storing key: #{key} (vnode: #{vnode_idx}, node: #{inspect(node())}, pid: #{inspect(self())})"
    )

    Agent.update(via(vnode_idx), &Map.put(&1, key, value))
  end

  def export(vnode_idx) do
    maybe_spawn(vnode_idx)
    Agent.get(via(vnode_idx), & &1)
  end

  defp maybe_spawn(vnode_idx) do
    case Registry.lookup(Dyn.Ring.VnodeRegistry, vnode_idx) do
      [] ->
        DynamicSupervisor.start_child(
          Dyn.Ring.VnodeSupervisor,
          {Dyn.Ring.Vnode, name: via(vnode_idx)}
        )

      _ ->
        :ok
    end
  end

  defp via(vnode_idx) do
    {:via, Registry, {Dyn.Ring.VnodeRegistry, vnode_idx}}
  end
end
