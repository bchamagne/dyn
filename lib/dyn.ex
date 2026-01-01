defmodule Dyn do
  @moduledoc """
  Documentation for `Dyn`.
  """

  def config(key),
    do:
      Map.get(
        %{
          r: Application.fetch_env!(:dyn, :r),
          w: Application.fetch_env!(:dyn, :w),
          vnodes: Application.fetch_env!(:dyn, :vnodes)
        },
        key
      )

  def put(key, value) do
    vnode_index = Dyn.Ring.Helper.key_to_vnode_idx(key, config(:vnodes))
    replicas = Dyn.Ring.get_vnode_preflist(vnode_index)

    {results, _bad_nodes} =
      :rpc.multicall(replicas, Dyn.Ring, :put_local, [vnode_index, key, value])

    if results |> Enum.filter(&(&1 == :ok)) |> Enum.count() >= config(:w) do
      :ok
    else
      {:error, :insufficient_successful_writes}
    end
  end

  def get(key) do
    vnode_index = Dyn.Ring.Helper.key_to_vnode_idx(key, config(:vnodes))
    replicas = Dyn.Ring.get_vnode_preflist(vnode_index)

    {results, _bad_nodes} =
      :rpc.multicall(replicas, Dyn.Ring, :get_local, [vnode_index, key])

    if results |> Enum.count() >= config(:r) do
      {:ok, results}
    else
      {:error, :insufficient_successful_reads}
    end
  end
end
