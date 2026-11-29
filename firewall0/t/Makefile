#VERBOSE = -v
VERBOSE =

SCRIPTS = \
	00-test_clean_rule.sh \
	01-test_clean_alias.sh \
	02-test_clean_category.sh \
	10-test_add_category.sh \
	11-test_add_alias.sh \
	12-test_add_rule.sh \
	13-test_disable_rule.sh \
	14-test_enable_rule.sh \
	20-test_nc.sh


all:
	
test :
	prove $(VERBOSE) $(SCRIPTS)

