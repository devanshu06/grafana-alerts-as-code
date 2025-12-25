local eksAlerts = import './platform/eks/alerts.jsonnet';
local rdsAlerts = import './platform/rds/alerts.jsonnet';
local certAlerts = import './platform/certificates/alerts.jsonnet';
local elasticacheAlerts = import './platform/elasticache/alerts.jsonnet';
local containerAlerts = import './platform/container/alerts.jsonnet';
local otpsAlerts = import './platform/otps/alerts.jsonnet';
local sqsAlerts = import './platform/sqs/alerts.jsonnet';
local vpnAlerts = import './platform/vpn/alerts.jsonnet';
local dataWarehouseAlerts = import './platform/data-warehouse/alerts.jsonnet';
local apiGwAlerts = import './platform/api-gw/alerts.jsonnet';
local cloudfrontAlerts = import './platform/cloudfront/alerts.jsonnet';
local sloAlerts = import './platform/slo/alerts.jsonnet';

eksAlerts + rdsAlerts + certAlerts + elasticacheAlerts + containerAlerts + otpsAlerts + sqsAlerts + vpnAlerts + dataWarehouseAlerts + apiGwAlerts + cloudfrontAlerts + sloAlerts
