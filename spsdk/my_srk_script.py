from spsdk.image.ahab.ahab_srk import SRKTable, SRKRecordV2
from spsdk.crypto.keys import PublicKey
from spsdk.utils.config import Config
import os
import yaml

def main():
    os.chdir('pki_mldsa65')
    with open('srk_config.yaml', 'r') as f:
        data = yaml.safe_load(f)
    print("Parsing keys")
    # Config is a class initialized with dict
    cfg = Config(data['srk_table'])

    # We must set SRK_RECORD = SRKRecordV2 in the class or instance to parse MLDSA
    class MySRKTable(SRKTable):
        SRK_RECORD = SRKRecordV2
        VERSION = 0x21
        TAG = 0x88

    srk_table = MySRKTable.load_from_config(cfg)
    out = srk_table.export()
    with open("srk_table.bin", "wb") as f:
        f.write(out)

    print("SRK Table created.")

if __name__ == "__main__":
    main()
