local folderTemplate = import 'templates/folder-template.jsonnet';
local notificationTemplate = import 'templates/notification-channel-template.jsonnet';
local notificationPolicyTemplate = import 'templates/notification-policy-template.jsonnet';

local environments = ['stage', 'prod'];

// Secrets config - in a real deployment, replace these strings with std.extVar(...) 
// or Top Level Arguments (TLA) to inject secrets securely at runtime.
local secrets = {
  stage: {
    slackUrl: '${STAGE_SLACK_URL}',
    pagerDutyKey: '${STAGE_PAGERDUTY_KEY}',
    paymentsSlackUrl: '${STAGE_PAYMENTS_SLACK_URL}',
  },
  prod: {
    slackUrl: '${PROD_SLACK_URL}',
    pagerDutyKey: '${PROD_PAGERDUTY_KEY}',
    paymentsSlackUrl: '${PROD_PAYMENTS_SLACK_URL}',
  },
};

// Declarative routing config per env
local contactRouting = {
  stage: {
    defaults: {
      id: 'default',
      name: 'Stage Alerts',
      integrations: {
        slack: { url: secrets.stage.slackUrl },
        pagerduty: { integrationKey: secrets.stage.pagerDutyKey },
      },
    },
    byLabel: [
      {
        id: 'stage-payments',
        name: 'Stage Payments Alerts',
        matchers: [['team', '=', 'payments']],
        integrations: { slack: { url: secrets.stage.paymentsSlackUrl } },
      }
    ],
  },
  prod: {
    defaults: {
      id: 'default',
      name: 'Prod Alerts',
      integrations: {
        slack: { url: secrets.prod.slackUrl },
        pagerduty: { integrationKey: secrets.prod.pagerDutyKey },
      },
    },
    byLabel: [
      {
        id: 'prod-payments',
        name: 'Prod Payments Alerts',
        matchers: [['team', '=', 'payments']],
        integrations: { slack: { url: secrets.prod.paymentsSlackUrl } },
      }
    ],
  },
};

// Build resources
std.flattenArrays([
  [
    folderTemplate.createFolder(env),

    // contact points for each env (defaults + custom)
    notificationTemplate.createContactPointsForEnv(env, contactRouting[env]),
  ]
  for env in environments
] + [
  [
    // one global policy tree; defaultReceiver set to stage defaults (or choose a dedicated “Global Alerts”)
    notificationPolicyTemplate.createPolicyFromConfig(
      environments,
      contactRouting,
      contactRouting.stage.defaults.name
    ),
  ],
])