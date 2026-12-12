Mox.defmock(MqttDimplexGw.Dimplex.API.TestHost, for: MqttDimplexGw.Dimplex.API.Host)
Application.put_env(:mqtt_dimplex_gw, :dimplex_host_impl, MqttDimplexGw.Dimplex.API.TestHost)

ExUnit.start(capture_log: true)
