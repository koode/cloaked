import Config

config :cloaked, Cloak.TestVault,
  json_library: Jason,
  ciphers: [
    default:
      {Cloak.Ciphers.AES.GCM,
       tag: "AES.GCM.V1",
       key: Base.decode64!("3Jnb0hZiHIzHTOih7t2cTEPEpY98Tu1wvQkPfq/XwqE="),
       iv_length: 12},
    secondary:
      {Cloak.Ciphers.AES.GCM,
       tag: "AES.GCM.V2",
       key: Base.decode64!("/SEFNc1hMbLd33k6XREWf/BGFfMgWdeho6nUUMXvofo="),
       iv_length: 12}
  ]

config :logger, level: :warning
