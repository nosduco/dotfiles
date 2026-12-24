local M = {}

M.opts = {
  connections = {
    sshfs_args = {
      "-o reconnect",
      "-o ConnectTimeout=5",
      "-o follow_symlinks",
    },
  },
  handlers = {
    on_disconnect = {
      clean_mount_folders = true,
    },
  },
  ui = {
    confirm = {
      connect = false,
    },
  },
}

return M
