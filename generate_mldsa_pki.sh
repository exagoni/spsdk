#!/bin/bash
# Generate ML-DSA-65 PKI tree for AHAB Secure Boot
# This script generates the keys and creates a YAML snippet
# that you can inject into your AHAB container configuration.

set -e

# Make sure we're in an environment with spsdk_pqc installed
if ! python3 -c "from spsdk.crypto.keys import IS_DILITHIUM_SUPPORTED; exit(0 if IS_DILITHIUM_SUPPORTED else 1)"; then
    echo "Error: spsdk_pqc is not installed. Please install it using 'pip install spsdk_pqc' to enable ML-DSA support."
    exit 1
fi

OUT_DIR="pki_mldsa65"
mkdir -p "$OUT_DIR"

echo "Generating ML-DSA-65 key pairs..."
for i in {0..3}; do
    # Generate private key (nxpcrypto automatically extracts public key with .pub extension)
    nxpcrypto key generate -k mldsa65 -o "$OUT_DIR/srk_key${i}_private.pem" --force
done

echo "Generating SRK table configuration snippet..."
cat << EOF > "$OUT_DIR/ahab_srk_snippet.yaml"
# Paste this under your AHAB container configuration (e.g. in bootable_image.yaml or ahab_template.yaml)
# Note: For ML-DSA, AHAB version 2.0+ or specific container formats may be required.
srk_table:
  hash_algorithm: sha3_384
  srk_array:
    - $OUT_DIR/srk_key0_private.pub
    - $OUT_DIR/srk_key1_private.pub
    - $OUT_DIR/srk_key2_private.pub
    - $OUT_DIR/srk_key3_private.pub
EOF

echo "Successfully generated ML-DSA-65 PKI tree in $OUT_DIR."
echo "Created keys:"
ls -l $OUT_DIR/srk_key*.pem $OUT_DIR/srk_key*.pub
echo "Created AHAB config snippet: $OUT_DIR/ahab_srk_snippet.yaml"
