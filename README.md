# Charm.li Manual Optimizer

Converts scanned repair manuals to optimal formats with content-addressable deduplication.

**Achieves ~95% compression: 700GB → ~30GB**

## Features

- **JBIG2** for B&W pages (50-100x compression)
- **JPEG XL** for grayscale/color (30-60% smaller than JPEG)
- **Content-addressable deduplication** (30-50% shared pages across similar models)
- **Parquet metadata** partitioned by make for fast queries

## Installation

```bash
# Clone the repo
git clone https://github.com/Futur-Proof/charm-optimizer.git
cd charm-optimizer

# Run setup (installs dependencies)
chmod +x setup.sh
./setup.sh

# Activate environment
source venv/bin/activate
```

### Manual Installation

**System dependencies:**

```bash
# macOS
brew install jbig2enc jpeg-xl

# Ubuntu/Debian
sudo apt install jbig2enc libjxl-tools

# Fedora
sudo dnf install jbig2enc libjxl-tools
```

**Python dependencies:**

```bash
pip install -r requirements.txt
```

## Usage

```bash
# Basic usage
python optimize.py /path/to/charm_data ./output

# With options
python optimize.py /path/to/charm_data ./output \
    --dpi 150 \
    --quality 80

# Lossless mode (larger files)
python optimize.py /path/to/charm_data ./output --lossless
```

### Options

| Option | Default | Description |
|--------|---------|-------------|
| `--dpi` | 150 | Render resolution |
| `--quality` | 80 | JPEG XL quality (1-100) |
| `--lossless` | false | Use lossless JBIG2 |
| `--no-partition` | false | Don't partition Parquet by make |
| `--workers` | CPU count | Parallel workers |

## Output Structure

```
output/
├── pages/                    # Content-addressable storage
│   ├── ab/cd/abcd...1234.jb2
│   ├── ef/gh/efgh...5678.jxl
│   └── ...
├── manifests/               # Per-manual JSON manifests
│   ├── Acura/
│   │   └── Integra/
│   │       └── 1998_service.json
│   └── ...
└── metadata/                # Parquet metadata
    ├── make=Acura/
    │   └── part-0.parquet
    └── ...
```

## Compression Results

| Format | Use Case | Compression |
|--------|----------|-------------|
| JBIG2 (lossy) | B&W text pages | 50-100x |
| JBIG2 (lossless) | B&W text pages | 10-20x |
| JPEG XL | Grayscale/color | 3-5x vs JPEG |
| Deduplication | Shared pages | 30-50% reduction |

### Expected Results for charm.li

| Component | Size |
|-----------|------|
| Original (Squashfs) | ~700 GB |
| Unique B&W pages (JBIG2) | 10-20 GB |
| Unique grayscale/color (JXL) | 10-15 GB |
| Metadata (Parquet) | 10-50 MB |
| **Total optimized** | **20-40 GB** |

## Querying Metadata

```python
import pyarrow.parquet as pq

# Read all metadata
df = pq.read_table('output/metadata').to_pandas()

# Query specific make
df_honda = pq.read_table('output/metadata/make=Honda').to_pandas()

# Find duplicates
duplicates = df[df['is_duplicate'] == True]
print(f"Duplicate pages: {len(duplicates)}")
```

## License

MIT
