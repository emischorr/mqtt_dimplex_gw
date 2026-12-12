defmodule MqttDimplexGw.MixProject do
  use Mix.Project

  def project do
    [
      app: :mqtt_dimplex_gw,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      elixirc_paths: elixirc_paths(Mix.env()),
      releases: [
        mqtt_dimplex_gw: []
      ]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      mod: {MqttDimplexGw.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:tortoise311, "~> 0.12.3"},
      {:tesla, "~> 1.23"},
      {:jason, "~> 1.4"},
      {:mint, "~> 1.11"},
      {:mox, "~> 1.3", only: :test},
      {:bypass, "~> 2.1", only: :test}
    ]
  end
end
