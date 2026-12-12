defmodule MqttDimplexGw.Mqtt.HandlerTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog
  import Mox
  import ApiResponseFixtures

  alias MqttDimplexGw.Mqtt.Handler
  alias MqttDimplexGw.Dimplex.API.TestHost

  setup do
    bypass = Bypass.open()
    expect(TestHost, :base_url, fn -> "http://127.0.0.1:#{bypass.port()}/api" end)

    Bypass.stub(bypass, "PUT", "/api/heatingunit/WW/temperature", fn conn ->
      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.resp(200, ww_temp_response())
    end)

    # swap the registered Device process for one that never replies, so
    # Device.refresh/0 genuinely times out instead of just simulating the error
    real_device = Process.whereis(MqttDimplexGw.Device)
    true = Process.unregister(MqttDimplexGw.Device)

    unresponsive_device = spawn(fn -> Process.sleep(:infinity) end)
    Process.register(unresponsive_device, MqttDimplexGw.Device)

    on_exit(fn ->
      if Process.whereis(MqttDimplexGw.Device) == unresponsive_device do
        Process.unregister(MqttDimplexGw.Device)
      end

      Process.exit(unresponsive_device, :kill)

      if Process.alive?(real_device) do
        Process.register(real_device, MqttDimplexGw.Device)
      end
    end)

    :ok
  end

  test "handle_message/3 does not crash when Device does not respond to refresh" do
    log =
      capture_log(fn ->
        assert {:ok, %Handler{}} =
                 Handler.handle_message(
                   ["home", "set", "dimplex_gw", "warmwater_target_temp"],
                   "45",
                   %Handler{}
                 )
      end)

    assert log =~ "Device refresh timed out"
  end
end
