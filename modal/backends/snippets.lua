local M = {}

function M.choices()
  return {
    { text = 'Email – short thanks', subText = 'Thanks very much — that sounds good to me.', value = 'Thanks very much — that sounds good to me.' },
    { text = 'Meeting – reschedule', subText = 'Could we please move this to a later time? I have a conflict.', value = 'Could we please move this to a later time? I have a conflict.' },
    { text = 'Shell – cargo check', subText = 'cargo fmt && cargo clippy && cargo nextest run', value = 'cargo fmt && cargo clippy && cargo nextest run' },
  }
end

return M
