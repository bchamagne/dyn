defmodule Dyn.RingTest do
  use ExUnit.Case

  @n Application.compile_env!(:dyn, :n)
  @vnodes Application.compile_env!(:dyn, :vnodes)
  @nodes Application.compile_env!(:dyn, :nodes)

  test "A ring should be alive" do
    assert Process.alive?(Process.whereis(Dyn.Ring))
  end

  test "Ring state should be populated" do
    state = :sys.get_state(Dyn.Ring)
    assert Enum.count(state.vnodes) == @vnodes
    assert state.size == @vnodes

    nodes =
      state.vnodes
      |> Map.values()

    assert Enum.all?(nodes, &(&1 in @nodes))
  end

  test "Should be able to retrieve the vnode preflist" do
    for vnode_idx <- 0..(@vnodes - 1) do
      nodes = Dyn.Ring.get_vnode_preflist(vnode_idx)
      assert Enum.all?(nodes, &(&1 in @nodes))
      assert length(nodes) == @n
    end
  end
end
