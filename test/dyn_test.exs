defmodule DynTest do
  use ExUnit.ClusteredCase

  scenario "given a undersized cluster", cluster_size: 1 do
    node_setup %{cluster: c} do
      Application.put_env(:dyn, :vnodes, 1024)
      Application.put_env(:dyn, :nodes, Cluster.members(c))
      Application.put_env(:dyn, :n, 3)
      Application.put_env(:dyn, :r, 2)
      Application.put_env(:dyn, :w, 2)

      {:ok, _} = Application.ensure_all_started(:dyn)
    end

    test "Put/Get", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)

      assert {:error, :insufficient_successful_writes} =
               Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])

      assert {:error, :insufficient_successful_reads} =
               Cluster.call(Cluster.random_member(c), Dyn, :get, [key])
    end
  end

  scenario "given a minimum cluster", cluster_size: 2 do
    node_setup %{cluster: c} do
      Application.put_env(:dyn, :vnodes, 1024)
      Application.put_env(:dyn, :nodes, Cluster.members(c))
      Application.put_env(:dyn, :n, 3)
      Application.put_env(:dyn, :r, 2)
      Application.put_env(:dyn, :w, 2)

      {:ok, _} = Application.ensure_all_started(:dyn)
    end

    test "Put/Get", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])

      assert [
               {:ok, [value, value]},
               {:ok, [value, value]}
             ] = Cluster.map(c, Dyn, :get, [key])
    end

    test "Override values", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      value2 = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value2])

      assert [
               {:ok, [value2, value2]},
               {:ok, [value2, value2]}
             ] = Cluster.map(c, Dyn, :get, [key])
    end
  end

  scenario "given a healthy cluster", cluster_size: 3 do
    node_setup %{cluster: c} do
      Application.put_env(:dyn, :vnodes, 1024)
      Application.put_env(:dyn, :nodes, Cluster.members(c))
      Application.put_env(:dyn, :n, 3)
      Application.put_env(:dyn, :r, 2)
      Application.put_env(:dyn, :w, 2)

      {:ok, _} = Application.ensure_all_started(:dyn)
    end

    test "Put/Get", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])

      assert [
               {:ok, [value, value, value]},
               {:ok, [value, value, value]},
               {:ok, [value, value, value]}
             ] = Cluster.map(c, Dyn, :get, [key])
    end

    test "Override values", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      value2 = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value2])

      assert [
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]}
             ] = Cluster.map(c, Dyn, :get, [key])
    end
  end

  scenario "given a big healthy cluster", cluster_size: 6 do
    node_setup %{cluster: c} do
      Application.put_env(:dyn, :vnodes, 1024)
      Application.put_env(:dyn, :nodes, Cluster.members(c))
      Application.put_env(:dyn, :n, 3)
      Application.put_env(:dyn, :r, 2)
      Application.put_env(:dyn, :w, 2)

      {:ok, _} = Application.ensure_all_started(:dyn)
    end

    test "Put/Get", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])

      assert [
               {:ok, [value, value, value]},
               {:ok, [value, value, value]},
               {:ok, [value, value, value]},
               {:ok, [value, value, value]},
               {:ok, [value, value, value]},
               {:ok, [value, value, value]}
             ] = Cluster.map(c, Dyn, :get, [key])
    end

    test "Override values", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      value2 = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value2])

      assert [
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]},
               {:ok, [value2, value2, value2]}
             ] = Cluster.map(c, Dyn, :get, [key])
    end
  end

  scenario "One node dying should not impact", cluster_size: 4 do
    node_setup %{cluster: c} do
      Application.put_env(:dyn, :vnodes, 1024)
      Application.put_env(:dyn, :nodes, Cluster.members(c))
      Application.put_env(:dyn, :n, 3)
      Application.put_env(:dyn, :r, 2)
      Application.put_env(:dyn, :w, 2)

      {:ok, _} = Application.ensure_all_started(:dyn)
    end

    test "Put/Get", %{cluster: c} do
      key = :crypto.strong_rand_bytes(32)
      value = :crypto.strong_rand_bytes(32)
      assert :ok = Cluster.call(Cluster.random_member(c), Dyn, :put, [key, value])

      assert length(Cluster.members(c)) == 4
      Cluster.stop_node(c, Cluster.random_member(c))
      assert length(Cluster.members(c)) == 3

      assert {:ok, [value, value | _]} = Cluster.call(Cluster.random_member(c), Dyn, :get, [key])
    end
  end
end
