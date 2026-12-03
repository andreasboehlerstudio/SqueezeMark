local decimalSeparator = LOC "$$$/SqueezeMark/Locale/DecimalSeparator=."

local M = {}

function M.formatDecimal(value)
    return (value:gsub("[.,]", decimalSeparator))
end

return M
