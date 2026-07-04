.PHONY: setup download eda train test lint

VENV := .venv
PYTHON := $(VENV)/bin/python
PIP := $(VENV)/bin/pip

setup:
	python3 -m venv $(VENV)
	$(PIP) install --upgrade pip
	$(PIP) install -e ".[dev]"
	$(VENV)/bin/pre-commit install

download:
	$(PYTHON) -m oncoscreen.data.download.$(DATASET)

eda:
	$(PYTHON) -m oncoscreen.eda.run

train:
	$(PYTHON) -m oncoscreen.training.train

test:
	$(VENV)/bin/pytest

lint:
	$(VENV)/bin/ruff check src tests
	$(VENV)/bin/black --check src tests
	$(VENV)/bin/mypy src
