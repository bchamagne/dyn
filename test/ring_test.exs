defmodule Dyn.RingTest do
  use ExUnit.Case

  def config(key),
    do:
      Map.get(
        %{
          n: Application.fetch_env!(:dyn, :n),
          vnodes: Application.fetch_env!(:dyn, :vnodes),
          nodes: Application.fetch_env!(:dyn, :nodes)
        },
        key
      )

  test "A ring should be alive" do
    assert Process.alive?(Process.whereis(Dyn.Ring))
  end

  test "Ring state should be populated" do
    state = :sys.get_state(Dyn.Ring)
    assert Enum.count(state.vnodes) == config(:vnodes)
    assert state.size == config(:vnodes)

    nodes =
      state.vnodes
      |> Map.values()

    assert Enum.all?(nodes, &(&1 in config(:nodes)))
  end

  test "Should be able to retrieve the vnode preflist" do
    for vnode_idx <- 0..(config(:vnodes) - 1) do
      nodes = Dyn.Ring.get_vnode_preflist(vnode_idx)
      assert Enum.all?(nodes, &(&1 in config(:nodes)))
      assert length(nodes) == config(:n)
    end
  end
end
