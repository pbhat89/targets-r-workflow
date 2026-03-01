# Graph Outputs

This folder stores screenshots of the `tar_visnetwork()` DAG at different
stages of the pipeline, as well as plots exported from the model and EDA reports.

## How to generate and save the DAG

```r
library(targets)
library(visNetwork)

# Capture the visNetwork widget and save as HTML
net <- tar_visnetwork()
visSave(net, file = "wiki/graphs/pipeline_dag.html")

# For a PNG screenshot, open the HTML in a browser and use browser screenshot,
# or use the webshot2 package:
# webshot2::webshot("wiki/graphs/pipeline_dag.html",
#                   "wiki/graphs/pipeline_dag.png", vwidth = 1200, vheight = 600)
```

## What to capture (recommended)

| Filename | When to capture | What it shows |
|----------|----------------|---------------|
| `01_all_outdated.png` | Before first `tar_make()` | All nodes orange/grey |
| `02_all_uptodate.png` | After first `tar_make()` | All nodes green |
| `03_after_edit_functions.png` | After editing `load_data()` | Cascade of outdated nodes |
| `04_after_edit_process.png` | After editing `process_data()` | Partial invalidation |
| `05_eda_added.png` | After adding `eda_report` target | New node in DAG |
| `06_model_added.png` | After adding model targets | Full pipeline |

See `wiki/dag_reading_guide.md` for how to interpret these images.
