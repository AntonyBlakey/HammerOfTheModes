local node = require('modal.core.node')

local M = {}

local function sortedKeys(t)
    local keys = {}
    for k, _ in pairs(t or {}) do table.insert(keys, k) end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    return keys
end

local function styled(text, font, color)
    return hs.styledtext.new(text, { font = font, color = color })
end

local keyDisplayMap = { space = '␣' }

-- Pad a display key to a fixed visual width using spaces
local function padKey(displayKey, width)
    local visualLen = utf8.len(displayKey) or #displayKey
    local pad = width - visualLen
    if pad > 0 then
        return displayKey .. string.rep(' ', pad)
    end
    return displayKey
end

function M.render(ctx, currentNode, config)
    local p = config.overlay
    local c = p.colors
    local font = { name = p.font, size = p.textSize }
    local keyW = 2

    local modeName
    if ctx.mode == 'local' then
        modeName = ctx.appName or 'Local'
    else
        modeName = 'Global'
    end
    local headerParts = { modeName }
    for _, k in ipairs(ctx.path) do
        table.insert(headerParts, keyDisplayMap[k] or k)
    end
    local header = styled(table.concat(headerParts, ' → '), font, c.header)

    local headerIcon = nil
    if ctx.mode == 'local' and ctx.bundleId then
        headerIcon = hs.image.imageFromAppBundle(ctx.bundleId)
        if headerIcon then headerIcon = headerIcon:size({ w = p.lineHeight, h = p.lineHeight }) end
    end

    local entries = styled('', font, c.label)
    local entryCount = 0
    for _, k in ipairs(sortedKeys(currentNode.children or {})) do
        local child = currentNode.children[k]
        local label = child.label or ''
        local isGroup = node.isGroup(child)
        local suffix = isGroup and ' …' or ''
        local displayKey = keyDisplayMap[k] or k

        entries = entries .. styled(padKey(displayKey, keyW), font, c.key)
        entries = entries .. styled(' → ', font, c.header)
        entries = entries .. styled(label .. suffix .. '\n', font, isGroup and c.group or c.label)
        entryCount = entryCount + 1
    end

    local footer = styled('esc ', font, c.key)
    footer = footer .. styled('cancel    ', font, c.header)
    footer = footer .. styled('del ', font, c.key)
    footer = footer .. styled('back', font, c.header)

    return {
        header = header,
        headerIcon = headerIcon,
        headerLines = 1,
        entries = entries,
        entryLines = entryCount,
        footer = footer,
        footerLines = 1,
    }
end

return M
