"""
Example custom Checkov check: every taggable resource in this project
should carry a "Name" tag matching the project's naming convention.
This is illustrative - extend or replace with checks specific to your
own compliance requirements.
"""

from checkov.common.models.enums import CheckCategories, CheckResult
from checkov.terraform.checks.resource.base_resource_check import BaseResourceCheck


class NamePrefixTagCheck(BaseResourceCheck):
    def __init__(self):
        name = "Ensure taggable resources have a Name tag"
        id = "CKV_CXS_1"
        supported_resources = ["aws_instance", "aws_db_instance", "aws_s3_bucket"]
        categories = [CheckCategories.GENERAL_SECURITY]
        super().__init__(name=name, id=id, categories=categories, supported_resources=supported_resources)

    def scan_resource_conf(self, conf):
        tags = conf.get("tags")
        if not tags:
            return CheckResult.FAILED
        tags_dict = tags[0] if isinstance(tags, list) else tags
        if isinstance(tags_dict, dict) and "Name" in tags_dict:
            return CheckResult.PASSED
        return CheckResult.FAILED


check = NamePrefixTagCheck()
