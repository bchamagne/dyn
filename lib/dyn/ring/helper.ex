defmodule Dyn.Ring.Helper do
  @vnodes Application.compile_env!(:dyn, :vnodes)

  @spec key_to_vnode_idx(binary()) :: integer()
  def key_to_vnode_idx(key) when is_binary(key) do
    rem(:erlang.phash2(key), @vnodes)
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
