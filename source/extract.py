import csv
import logging

logger = logging.getLogger(__name__)
def read_csv(file_path:str) ->list:
    """
    Reads a CSV file and returns its contents as a list of dictionaries."""
    logger.info(f"Reading CSV file: {file_path}")
    print(f"Reading CSV file: {file_path}")
    with open(file_path, newline='', encoding='utf-8-sig') as f:
        reader = csv.DictReader(f)
        columns = reader.fieldnames
        rows = [tuple(row[col] or None for col in columns) for row in reader]
    logger.info(f"Finished reading CSV file: {file_path}. Total rows read: {len(rows)}")
    return rows
