.PHONY: test dry-run install validate-svg

test: validate-svg
	bash tests/test_suite.sh

validate-svg:
	python3 -c 'import glob, xml.etree.ElementTree as ET; svgs = sorted(glob.glob("docs/diagrams/*.svg")); assert svgs; [ET.parse(s) for s in svgs]; print(f"Valid XML: {len(svgs)} SVG(s)")'

dry-run:
	./install.sh --dry-run

install:
	./install.sh
