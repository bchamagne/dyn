defmodule Dyn.Ring.HelperTest do
  use ExUnit.Case

  alias Dyn.Ring.Helper

  test "produce a sequence" do
    assert [0, 1, 2] = Helper.sequence(0, 3, 31)
    assert [29, 30, 31, 0, 1] = Helper.sequence(29, 5, 31)
    assert [0, 1, 2] = Helper.sequence(0, 10, 2)
  end
end
