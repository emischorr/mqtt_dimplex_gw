defmodule MqttDimplexGw.DeviceTest do
  use ExUnit.Case, async: false

  import ExUnit.CaptureLog
  import Mox

  alias MqttDimplexGw.Device
  alias MqttDimplexGw.Dimplex.API.TestHost

  setup do
    bypass = Bypass.open()
    expect(TestHost, :base_url, fn -> "http://127.0.0.1:#{bypass.port}/api" end)

    original_adapter = Application.get_env(:tesla, :adapter)
    Application.put_env(:tesla, :adapter, {Tesla.Adapter.Mint, timeout: 50})
    on_exit(fn -> Application.put_env(:tesla, :adapter, original_adapter) end)

    state = %{
      mqtt_client_id: "test_client",
      config: [query_groups: ["GROUP_01"], filter_keys: ["status"], update_interval: 60_000]
    }

    {:ok, bypass: bypass, state: state}
  end

  test "handle_info(:update, state) does not crash when fetching groups times out", %{
    bypass: bypass,
    state: state
  } do
    # server replies slower than the shortened adapter timeout, forcing a genuine
    # {:error, {:error, :timeout}} from Dimplex.groups/1, matching the production crash
    Bypass.stub(bypass, "GET", "/api/functiondata/groups", fn conn ->
      Process.sleep(300)
      Plug.Conn.resp(conn, 200, "{}")
    end)

    log =
      capture_log(fn ->
        assert {:noreply, ^state} = Device.handle_info(:update, state)
      end)

    assert log =~ "Timed out fetching groups endpoint"

    # the client gave up on the slow request, so cowboy shuts the stub's handler
    # down with :shutdown; that is expected here, so don't let Bypass fail the test
    Bypass.pass(bypass)
  end
end
