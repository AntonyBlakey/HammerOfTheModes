local M = {}

function M.choices()
  return {
    { text = 'ChatGPT', subText = 'https://chatgpt.com', url = 'https://chatgpt.com' },
    { text = 'GitHub', subText = 'https://github.com', url = 'https://github.com' },
    { text = 'Gmail', subText = 'https://mail.google.com', url = 'https://mail.google.com' },
  }
end

return M
