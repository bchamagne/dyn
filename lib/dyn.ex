defmodule Dyn do
  @moduledoc """
  Documentation for `Dyn`.
  """

  @r Application.compile_env!(:dyn, :r)
  @w Application.compile_env!(:dyn, :w)
  def put(key, value) do
    vnode_index = Dyn.Ring.Helper.key_to_vnode_idx(key)
    replicas = Dyn.Ring.get_vnode_preflist(vnode_index)

    {results, bad_nodes} =
      :rpc.multicall(replicas, Dyn.Ring, :put_local, [vnode_index, key, value])

    if results |> Enum.filter(&(&1 == :ok)) |> Enum.count() >= @w do
      {:ok, Enum.zip(replicas -- bad_nodes, results)}
    else
      {:error, :insufficient_successful_writes}
    end
  end

  def get(key) do
    vnode_index = Dyn.Ring.Helper.key_to_vnode_idx(key)
    replicas = Dyn.Ring.get_vnode_preflist(vnode_index)

    {results, bad_nodes} =
      :rpc.multicall(replicas, Dyn.Ring, :get_local, [vnode_index, key])

    if results |> Enum.count() >= @r do
      {:ok, Enum.zip(replicas -- bad_nodes, results)}
    else
      {:error, :insufficient_successful_writes}
    end
  end
end
