defmodule Dyn.Ring do
  use Agent

  def data_dir, do: Application.fetch_env(:dyn, :data_dir)
  def all_nodes, do: Application.fetch_env!(:dyn, :nodes)

  def n, do: Application.fetch_env!(:dyn, :n)

  def start_link([]) do
    Agent.start_link(
      fn ->
        %{
          size: Application.fetch_env!(:dyn, :vnodes),
          vnodes: vnodes_association()
        }
      end,
      name: __MODULE__
    )
  end

  def put_local(vnode_idx, key, value) do
    vnode_pid =
      case Registry.lookup(Dyn.Ring.VnodeRegistry, vnode_idx) do
        [] ->
          {:ok, pid} =
            DynamicSupervisor.start_child(
              Dyn.Ring.VnodeSupervisor,
              {Dyn.Ring.Vnode, name: Dyn.Ring.Vnode.via(vnode_idx)}
            )

          pid

        [{pid, _}] ->
          pid
      end

    Dyn.Ring.Vnode.put(vnode_pid, key, value)
  end

  def get_local(vnode_idx, key) do
    vnode_pid =
      case Registry.lookup(Dyn.Ring.VnodeRegistry, vnode_idx) do
        [] ->
          {:ok, pid} =
            DynamicSupervisor.start_child(
              Dyn.Ring.VnodeSupervisor,
              {Dyn.Ring.Vnode, name: Dyn.Ring.Vnode.via(vnode_idx)}
            )

          pid

        [{pid, _}] ->
          pid
      end

    Dyn.Ring.Vnode.get(vnode_pid, key)
  end

  @doc """
  The preflist is the list of N replicas that should store a value at given vnode_idx.

  We create it by getting the nodes bound to the next vnode indices until we have N **distinct** nodes.
  """
  def get_vnode_preflist(vnode_idx, acc \\ MapSet.new()) do
    node = Agent.get(__MODULE__, &Map.get(&1.vnodes, vnode_idx))
    acc = MapSet.put(acc, node)

    if MapSet.size(acc) >= n() do
      MapSet.to_list(acc)
    else
      get_vnode_preflist(
        rem(vnode_idx + 1, Application.get_env(:dyn, :vnodes)),
        acc
      )
    end
  end

  defp vnodes_association() do
    nodes = all_nodes()
    node_count = length(nodes)

    0..(Application.fetch_env!(:dyn, :vnodes) - 1)
    |> Enum.reduce(%{}, fn vnode_idx, acc ->
      Map.put(acc, vnode_idx, Enum.at(nodes, Jumper.slot(vnode_idx, node_count)))
    end)
  end
end
