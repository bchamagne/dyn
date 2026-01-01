defmodule Dyn.Ring do
  use Agent

  def config(key),
    do:
      Map.get(
        %{
          data_dir: Application.fetch_env(:dyn, :data_dir),
          nodes: Application.fetch_env!(:dyn, :nodes),
          vnodes: Application.fetch_env!(:dyn, :vnodes),
          n: Application.fetch_env!(:dyn, :n)
        },
        key
      )

  def start_link([]) do
    Agent.start_link(
      fn ->
        %{
          size: config(:vnodes),
          vnodes: vnodes_association()
        }
      end,
      name: __MODULE__
    )
  end

  def put_local(vnode_idx, key, value) do
    Dyn.Ring.Vnode.put(vnode_idx, key, value)
  end

  def get_local(vnode_idx, key) do
    Dyn.Ring.Vnode.get(vnode_idx, key)
  end

  @doc """
  The preflist is the list of N replicas that should store a value at given vnode_idx.

  We create it by getting the nodes bound to the next vnode indices until we have N **distinct** nodes.
  """
  def get_vnode_preflist(vnode_idx, acc \\ MapSet.new()) do
    node = Agent.get(__MODULE__, &Map.get(&1.vnodes, vnode_idx))
    acc = MapSet.put(acc, node)

    if MapSet.size(acc) >= config(:n) || MapSet.size(acc) >= length(config(:nodes)) do
      MapSet.to_list(acc)
    else
      get_vnode_preflist(
        rem(vnode_idx + 1, config(:vnodes)),
        acc
      )
    end
  end

  @doc """
  Bound to current and given node
  """
  def get_vnodes_bound_to_node(node) do
    0..(config(:vnodes) - 1)
    |> Enum.filter(fn vnode_idx ->
      # TODO: cache preflists in the ring state
      nodes = get_vnode_preflist(vnode_idx)
      node in nodes && Node.self() in nodes
    end)
  end

  defp vnodes_association() do
    nodes = config(:nodes)
    node_count = length(nodes)

    0..(Application.fetch_env!(:dyn, :vnodes) - 1)
    |> Enum.reduce(%{}, fn vnode_idx, acc ->
      Map.put(acc, vnode_idx, Enum.at(nodes, Jumper.slot(vnode_idx, node_count)))
    end)
  end
end
