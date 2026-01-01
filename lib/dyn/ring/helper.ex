defmodule Dyn.Ring.Helper do
  @spec key_to_vnode_idx(binary(), integer()) :: integer()
  def key_to_vnode_idx(key, divisor) when is_binary(key) do
    rem(:erlang.phash2(key), divisor)
  end

  @spec sequence(integer(), integer(), integer()) :: list(integer())
  def sequence(from_idx, size, max_idx) do
    from_idx..(from_idx + size - 1)
    |> Enum.map(fn i ->
      rem(i, max_idx + 1)
    end)
    |> Enum.uniq()
  end
end
