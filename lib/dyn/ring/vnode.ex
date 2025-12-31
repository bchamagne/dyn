defmodule Dyn.Ring.Vnode do
  use Agent

  def start_link(opts) do
    Agent.start_link(fn -> %{} end, opts)
  end

  def via(vnode_idx) do
    {:via, Registry, {Dyn.Ring.VnodeRegistry, vnode_idx}}
  end

  def get(vnode, key) when is_binary(key) do
    Agent.get(vnode, &Map.get(&1, key))
  end

  def put(vnode, key, value) when is_binary(key) do
    Agent.update(vnode, &Map.put(&1, key, value))
  end
end
