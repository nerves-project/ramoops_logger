# SPDX-FileCopyrightText: 2026 Lars Wikman
#
# SPDX-License-Identifier: Apache-2.0
#
defmodule Mix.Tasks.RamoopsLogger.InstallTest do
  use ExUnit.Case, async: true

  import Igniter.Test

  defp install(igniter) do
    Igniter.compose_task(igniter, "ramoops_logger.install", [])
  end

  test "writes nothing" do
    igniter =
      test_project(
        files: %{
          "config/config.exs" => "import Config\n\nconfig :logger, backends: [RingLogger]\n",
          "config/target.exs" => "import Config\n"
        }
      )
      |> install()
      |> assert_unchanged()

    assert igniter.notices == []
    assert igniter.warnings == []
  end

  test "warns about the v0.3 logger backend" do
    igniter =
      test_project(
        files: %{
          "config/target.exs" => """
          import Config

          config :logger, backends: [RamoopsLogger, RingLogger]
          """
        }
      )
      |> install()
      |> assert_unchanged()

    assert [warning] = igniter.warnings
    assert warning =~ "config/target.exs"
  end
end
