from engine.step_handlers.registry import register_handler
from engine.step_handlers.approval import ApprovalStepHandler
from engine.step_handlers.slack_message import SlackMessageStepHandler
from engine.step_handlers.jira_ticket import JiraTicketStepHandler
from engine.step_handlers.email_handler import EmailStepHandler
from engine.step_handlers.http_call import (
    HttpCallStepHandler,
    ConditionStepHandler,
    WaitStepHandler,
    TransformStepHandler,
    FailTestStepHandler,
)


def register_builtin_handlers() -> None:
    register_handler(ApprovalStepHandler())
    register_handler(SlackMessageStepHandler())
    register_handler(JiraTicketStepHandler())
    register_handler(EmailStepHandler())
    register_handler(HttpCallStepHandler())
    register_handler(ConditionStepHandler())
    register_handler(WaitStepHandler())
    register_handler(TransformStepHandler())
    register_handler(FailTestStepHandler())
