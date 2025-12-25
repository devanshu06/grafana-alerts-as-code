local alertUtils = import "../lib/alert-utils.libsonnet";

function(env, confs)
  [
    (
      /* ---------- per-alert helpers & defaults ---------- */
      local annotations = if std.objectHas(conf, "annotations") then conf.annotations else {};
      local forDur = if std.objectHas(conf, "for") then conf["for"] else "1m";
      local evaluator = if std.objectHas(conf, "evaluator") then conf.evaluator else { type: "gt", params: [100] };
      local datasource = if std.objectHas(conf, "datasourceUid") then conf.datasourceUid else "ds-scout-altinity-ch";
      local labels = { env: env } + (if std.objectHas(conf, "labels") then conf.labels else {});
      local intervalSec = if std.objectHas(conf, "interval") then conf.interval else 60;
      local reducer = if std.objectHas(conf, "reducer") then conf.reducer else "last";
      local reduceSettings = if std.objectHas(conf, "reduceSettings") then conf.reduceSettings else { mode: "" };
      /* Build ClickHouse query model:
         – rawSql / rawQuery → SQL-editor mode
         – query (string)   → SQL-editor mode (macros allowed)
         – query (object)   → Builder payload via chQuery.build */
      local queryModel =
        if std.objectHas(conf, "rawSql") || std.objectHas(conf, "rawQuery") then {
          queryType: "SQL",
          format: "time_series",
          editorMode: "sql",
          database: if std.objectHas(conf, "database") then conf.database else "default",
          table: if std.objectHas(conf, "table") then conf.table else "otel_metrics_gauge",
          dateTimeColDataType: if std.objectHas(conf, "dateTimeColDataType") then conf.dateTimeColDataType else "TimeUnix",
          dateTimeType: if std.objectHas(conf, "dateTimeType") then conf.dateTimeType else "DATETIME64",
          rawQuery: if std.objectHas(conf, "rawQuery") then conf.rawQuery else conf.rawSql,
        }
        else if std.objectHas(conf, "query") && std.type(conf.query) == "string" then {
          queryType: "SQL",
          format: "time_series",
          editorMode: "sql",
          database: if std.objectHas(conf, "database") then conf.database else "default",
          table: if std.objectHas(conf, "table") then conf.table else "otel_metrics_gauge",
          dateTimeColDataType: if std.objectHas(conf, "dateTimeColDataType") then conf.dateTimeColDataType else "TimeUnix",
          dateTimeType: if std.objectHas(conf, "dateTimeType") then conf.dateTimeType else "DATETIME64",
          datasource: {
            type: "vertamedia-clickhouse-datasource",
            uid: datasource,
          },
          useWindowFuncForMacros: true,
          query: conf.query,
        }
        else {};

      /* ---------- emit the rule ---------- */
      alertUtils.rule.buildRule(
        conf.name + "-" + env, /* name        */
        conf.uid + "-" + env, /* uid         */
        conf.title + " (" + env + ")", /* title       */
        "Alerts-" + env, /* folderUid   */
        intervalSec, /* intervalSec */
        forDur,
        labels,
        annotations,
        reducer,
        reduceSettings,
        evaluator,
        datasource,
        queryModel,
      )
    )
    for conf in confs
  ]
