# SPDX-FileCopyrightText: 2026 Lars Wikman
#
# SPDX-License-Identifier: Apache-2.0
#
defmodule Mix.Tasks.RamoopsLogger.Install.Docs do
  @moduledoc false

  @spec short_doc() :: String.t()
  def short_doc() do
    "Installs ramoops_logger in your Nerves project."
  end

  @spec example() :: String.t()
  def example() do
    "mix igniter.install ramoops_logger"
  end

  @spec long_doc() :: String.t()
  def long_doc() do
    """
    #{short_doc()}

    RamoopsLogger registers its logger handler when the `:ramoops_logger`
    application starts and its defaults work on most official Nerves systems,
    so the installer writes no configuration.

    It warns when a config file still mentions `RamoopsLogger`.
    RamoopsLogger v0.3 and earlier were set up as a
    `config :logger, backends: [...]` entry, which no longer works.

    ## Example

    ```bash
    #{example()}
    ```
    """
  end
end

if Code.ensure_loaded?(Igniter) do
  defmodule Mix.Tasks.RamoopsLogger.Install do
    @shortdoc "#{__MODULE__.Docs.short_doc()}"

    @moduledoc __MODULE__.Docs.long_doc()

    use Igniter.Mix.Task

    @config_files ~w(config.exs target.exs host.exs dev.exs test.exs prod.exs runtime.exs)

    @impl Igniter.Mix.Task
    def info(_argv, _composing_task) do
      %Igniter.Mix.Task.Info{group: :ramoops_logger, example: __MODULE__.Docs.example()}
    end

    @impl Igniter.Mix.Task
    def igniter(igniter) do
      case Enum.filter(@config_files, &mentions_ramoops_logger?(igniter, &1)) do
        [] ->
          igniter

        files ->
          Igniter.add_warning(igniter, """
          ramoops_logger: RamoopsLogger is no longer a Logger backend. Remove it
          from the logger configuration in config/#{Enum.join(files, ", config/")}.
          """)
      end
    end

    defp mentions_ramoops_logger?(igniter, file) do
      path = Path.join("config", file)

      Igniter.exists?(igniter, path) and
        igniter
        |> Igniter.include_existing_file(path)
        |> Map.fetch!(:rewrite)
        |> Rewrite.source!(path)
        |> Rewrite.Source.get(:content)
        |> String.contains?("RamoopsLogger")
    end
  end
else
  defmodule Mix.Tasks.RamoopsLogger.Install do
    @shortdoc "#{__MODULE__.Docs.short_doc()} | Install `igniter` to use"

    @moduledoc __MODULE__.Docs.long_doc()

    use Mix.Task

    @impl Mix.Task
    def run(_argv) do
      Mix.shell().error("""
      The task 'ramoops_logger.install' requires igniter. Please install igniter and try again.

      For more information, see: https://igniter.hexdocs.pm/readme.html#installation
      """)

      exit({:shutdown, 1})
    end
  end
end
