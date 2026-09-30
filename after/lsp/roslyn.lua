-- Roslyn LSP server settings — mirrors what VS Code's C# extension enables.
-- Auto-loaded by Neovim 0.11 from after/lsp/<server>.lua — must return a table.
--
-- Settings use a pipe-delimited namespace (e.g. "csharp|inlay_hints") because
-- that's how the Roslyn server expects them — it matches VS Code's internal format.

---@diagnostic disable: missing-fields
return {
  settings = {
    -- Analyze open files by default. Change to "fullSolution" if you want
    -- project-wide diagnostics (uses more CPU/memory).
    ["csharp|background_analysis"] = {
      dotnet_analyzer_diagnostics_scope = "fullSolution",
      dotnet_compiler_diagnostics_scope = "fullSolution",
    },

    -- Code lens: shows reference counts and test indicators above methods.
    ["csharp|code_lens"] = {
      dotnet_enable_references_code_lens = true,
      dotnet_enable_tests_code_lens = true,
    },

    -- Completion: auto-import from unimported namespaces, regex helpers, etc.
    ["csharp|completion"] = {
      dotnet_provide_regex_completions = true,
      dotnet_show_completion_items_from_unimported_namespaces = true,
      dotnet_show_name_completion_suggestions = true,
    },

    -- Inlay hints: show inferred types, parameter names, etc. inline.
    -- Your config already has vim.lsp.inlay_hint.enable(true) so these render.
    ["csharp|inlay_hints"] = {
      csharp_enable_inlay_hints_for_implicit_object_creation = true,
      csharp_enable_inlay_hints_for_implicit_variable_types = true,
      csharp_enable_inlay_hints_for_lambda_parameter_types = true,
      csharp_enable_inlay_hints_for_types = true,
      dotnet_enable_inlay_hints_for_indexer_parameters = true,
      dotnet_enable_inlay_hints_for_literal_parameters = true,
      dotnet_enable_inlay_hints_for_object_creation_parameters = true,
      dotnet_enable_inlay_hints_for_other_parameters = true,
      dotnet_enable_inlay_hints_for_parameters = true,
      -- Suppress noisy hints where the parameter name is obvious from context.
      dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
      dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
      dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
    },

    -- Search reference assemblies for go-to-definition and symbol search.
    ["csharp|symbol_search"] = {
      dotnet_search_reference_assemblies = true,
    },

    -- Organize imports when formatting.
    ["csharp|formatting"] = {
      dotnet_organize_imports_on_format = true,
    },
  },
}
