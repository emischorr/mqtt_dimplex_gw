import Config

config :logger, level: :info

config :logger, :default_formatter, format: "[$date] [$time] [$level] $message\n"
