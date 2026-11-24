local M = {}
local namespace = vim.api.nvim_create_namespace("chep-java-lens")

local query_source = [[
  (import_declaration (scoped_identifier name: (identifier) @symbol) .)
  (method_invocation name: (identifier) @symbol)
  (type_identifier) @symbol
]]

local function is_external(location, root)
  local uri = location.targetUri or location.uri
  if vim.startswith(uri, "jdt://") then
    return true
  end
  return vim.startswith(uri, "file://")
    and not vim.startswith(vim.fs.normalize(vim.uri_to_fname(uri)), root)
end

function M.attach(client, bufnr)
  local definition = "textDocument/definition"
  local references = "textDocument/references"
  local root = vim.fs.normalize(client.root_dir):gsub("/+$", "") .. "/"
  local group = vim.api.nvim_create_augroup("ChepJavaLens" .. bufnr, { clear = true })
  local revision = 0

  local function refresh()
    revision = revision + 1
    local current = revision
    local changedtick = vim.api.nvim_buf_get_changedtick(bufnr)

    local function valid()
      return current == revision and vim.api.nvim_buf_is_loaded(bufnr)
        and vim.api.nvim_buf_get_changedtick(bufnr) == changedtick
        and vim.lsp.buf_is_attached(bufnr, client.id)
    end

    vim.defer_fn(function()
      if not valid() then
        return
      end

      local parser = vim.treesitter.get_parser(bufnr, "java", { error = false })
      if not parser then
        return
      end

      local query = vim.treesitter.query.parse("java", query_source)
      local tree = parser:parse()[1]
      local document = vim.lsp.util.make_text_document_params(bufnr)
      local candidates = {}
      for _, node in query:iter_captures(tree:root(), bufnr) do
        local row, col = node:start()
        candidates[#candidates + 1] = { row = row, col = col, name = vim.treesitter.get_node_text(node, bufnr) }
      end

      vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)
      local displayed = {}
      local summaries = {}
      local index = 0

      local function next_symbol()
        index = index + 1
        local candidate = candidates[index]
        if not candidate or not valid() then
          return
        end

        local row, col = candidate.row, candidate.col
        local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
        local params = {
          textDocument = document,
          position = { line = row, character = vim.str_utfindex(line, client.offset_encoding, col) },
        }
        client:request(definition, params, function(err, locations)
          if not valid() then
            return
          end

          local location = not err and locations and (locations.uri and locations or locations[1])
          if not location or not is_external(location, root) then
            next_symbol()
            return
          end

          local range = location.targetSelectionRange or location.range
          local key = vim.inspect({ location.targetUri or location.uri, range.start, range["end"], candidate.name })
          local function show(summary)
            summaries[key] = summary
            local labels = displayed[row] or {}
            displayed[row] = labels
            if not labels[key] then
              labels[key] = true
              labels[#labels + 1] = candidate.name .. " · " .. summary
              labels.mark = vim.api.nvim_buf_set_extmark(bufnr, namespace, row, 0, {
                id = labels.mark,
                virt_lines = { { { line:match("^%s*") .. table.concat(labels, " | "), "LspLens" } } },
                virt_lines_above = true,
              })
            end
            next_symbol()
          end

          if summaries[key] then
            show(summaries[key])
            return
          end

          local reference_params = vim.tbl_extend("force", params, { context = { includeDeclaration = false } })
          client:request(references, reference_params, function(ref_err, result)
            if not valid() then
              return
            end
            if not ref_err and result and #result > 0 then
              show(#result == 1 and "1 referência" or (#result .. " referências"))
              return
            end

            client:request("textDocument/documentHighlight", params, function(highlight_err, highlights)
              if valid() then
                local count = not highlight_err and highlights and #highlights or 0
                local label = count == 1 and "1 referência no arquivo" or (count .. " referências no arquivo")
                show(count > 0 and label or "definição externa")
              end
            end, bufnr)
          end, bufnr)
        end, bufnr)
      end

      next_symbol()
    end, 300)
  end

  vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "DiagnosticChanged", "TextChanged", "InsertLeave" }, {
    group = group,
    buffer = bufnr,
    callback = refresh,
  })
  vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    buffer = bufnr,
    callback = function(event)
      if event.data.client_id == client.id then
        revision = revision + 1
        vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)
        vim.api.nvim_del_augroup_by_id(group)
      end
    end,
  })
  refresh()
end

return M
