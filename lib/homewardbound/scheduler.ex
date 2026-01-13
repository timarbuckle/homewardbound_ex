defmodule Homewardbound.Scheduler do
  @moduledoc """
  Scheduler for automated tasks like cat data updates.
  Replaces the Django cron job functionality.
  """

  use Quantum, otp_app: :homewardbound
end
