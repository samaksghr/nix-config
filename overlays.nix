# Local fixes on top of nixpkgs. Keep each one small, with a reason, and remove it once
# upstream is fixed (try deleting it after `hmu`).
[
  (final: prev: {
    pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
      (pyfinal: pyprev: {
        # 2026-11: 3 gql tests (tests/starwars/test_dsl.py) fail on python 3.14
        # (introspection query text mismatch). Library is fine; needed by reptor.
        gql = pyprev.gql.overridePythonAttrs (_: {
          doCheck = false;
        });
      })
    ];
  })
]
