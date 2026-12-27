import json
from pathlib import Path
from pyspark.sql import SparkSession

spark = SparkSession.builder.master("local[2]").config("spark.ui.enabled","false").config("spark.sql.shuffle.partitions","8").getOrCreate()
try:
    # Only execute the reviewed local notebook shipped here.
    cell = json.loads(Path("Delivery.ipynb").read_text())["cells"][0]
    exec("".join(cell["source"]), {"spark": spark})
finally:
    spark.stop()
