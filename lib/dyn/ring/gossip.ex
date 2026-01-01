defmodule Dyn.Ring.Gossip do
  require Logger

  use GenServer

  def start_link([]) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  def init([]) do
    :net_kernel.monitor_nodes(true)
    {:ok, nil}
  end

  def handle_info({:nodeup, node}, state) do
    Task.start(__MODULE__, :populate, [node])
    Logger.info("Nodeup: #{node}")
    {:noreply, state}
  end

  def handle_info({:nodedown, node}, state) do
    Logger.info("Nodedown: #{node}")
    {:noreply, state}
  end

  def handle_info(msg, state) do
    Logger.warning("Unexpected msg: #{inspect(msg)}")
    {:noreply, state}
  end

  def populate(node) do
    Dyn.Ring.get_vnodes_bound_to_node(node)
    |> Task.async_stream(fn vnode_idx ->
      case Dyn.Ring.Vnode.export(vnode_idx) do
        kvs when map_size(kvs) == 0 ->
          :ok

        kvs ->
          Logger.info("Populating #{node} (vnode: #{vnode_idx}, values: #{map_size(kvs)})")
          :rpc.call(node, Dyn.Ring.Gossip, :load, [vnode_idx, kvs])
      end
    end)
    |> Stream.run()
  end

  def load(vnode_idx, kvs) do
    Enum.each(kvs, fn {k, v} ->
      Dyn.Ring.put_local(vnode_idx, k, v)
    end)
  end
end
