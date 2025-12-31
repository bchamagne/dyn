import Config

config :dyn,
  data_dir: "/tmp/dyn/",
  vnodes: 1024,
  nodes: [
    :"node1@127.0.0.1",
    :"node2@127.0.0.1",
    :"node3@127.0.0.1",
    :"node4@127.0.0.1"
  ],
  n: 3,
  r: 2,
  w: 2

import_config("#{Mix.env()}.exs")
