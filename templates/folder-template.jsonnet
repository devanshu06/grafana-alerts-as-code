local folderutils = import '../lib/folder-utils.libsonnet';

{
  createFolder(env)::
    folderutils.folder.new(
      'Alerts-' + env,
      {
        title: 'Alerts-' + env,
        uid: 'Alerts-' + env,
        orgId: 1,
      }
    ),
}