# python-fx for qiling, patched for python 3.14
#
# nixpkgs disables python-fx on 3.14 for a NameError at import of pyfx: the
# antlr 4.13-generated listener/visitor end with `del JSONPathParser`
# (anti-shadowing cleanup); py3.14 lazy annotations (PEP 649) resolve
# `ctx: JSONPathParser...` after module execution, when the name is gone.
{ pkgs }:
(pkgs.python3Packages.python-fx.override {
  pythonAtLeast = pkgs.lib.const false;
}).overrideAttrs
  (
    final: prev: {
      # fx's integration tests use asyncio.get_event_loop(), removed in py3.14
      doCheck = false;
      dontUsePytestCheck = 1;
      postPatch = (prev.postPatch or "") + ''
        substituteInPlace src/pyfx/model/common/jsonpath/JSONPathListener.py \
          --replace-fail "del JSONPathParser" ""
        substituteInPlace src/pyfx/model/common/jsonpath/JSONPathVisitor.py \
          --replace-fail "del JSONPathParser" ""
      '';
    }
  )
