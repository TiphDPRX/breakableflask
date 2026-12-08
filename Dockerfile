# Droits minimum pour le token GitHub du pipeline
permissions:
  contents: read

env:
  IMAGE_NAME: breakableflask
  # Version de Trivy connue comme saine (voir CVE-2026-33634)
  TRIVY_VERSION: v0.69.3

jobs:
  Dependances:
    runs-on: ubuntu-latest
    steps:
      - name: Récupération du code
        uses: actions/checkout@v4

      - name: Dependances - scan de requirements.txt avec Trivy
        # v0.35.0 = seule version de trivy-action non compromise en mars 2026 (release immuable)
        uses: aquasecurity/trivy-action@v0.35.0
        with:
          version: ${{ env.TRIVY_VERSION }}
          scan-type: fs
          scan-ref: .
          scanners: vuln
          # On ne contrôle que requirements.txt (pas les drivers de BDD optionnels)
          skip-files: database-requirements.txt
          severity: CRITICAL,HIGH
          ignore-unfixed: true
          format: table
          exit-code: '1'   # le job échoue si une vulnérabilité HIGH/CRITICAL est trouvée
