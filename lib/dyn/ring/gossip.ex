defmodule Dyn.Ring.Gossip do
  require Logger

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
