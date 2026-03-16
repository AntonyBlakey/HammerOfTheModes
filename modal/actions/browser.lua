local M = {}

function M.openURL(url)
  if url and url ~= '' then hs.urlevent.openURL(url) end
end

function M.googleSearch(query)
  if query and query ~= '' then
    hs.urlevent.openURL('https://www.google.com/search?q=' .. hs.http.encodeForQuery(query))
  end
end

return M
