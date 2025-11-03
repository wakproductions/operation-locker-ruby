require "operation_locker/version"

module OperationLocker
  class LockError < StandardError; end

  def operation_locked?(lockfile)
    File.exist?(lockfile)
  end

  def with_locking(lockfile, warn_only: false)
    if operation_locked?(lockfile)
      raise_lock_error(warn_only, lockfile)
      return
    end

    File.open(lockfile, 'w') {}
    begin
      yield
    ensure
      File.delete(lockfile) if File.exist?(lockfile)
    end
  end

  private

  # TODO not equipped for Rails rightnow, but these methods might come in handy for it
  # def lock_dir
  #   Rails.root.join('tmp', 'locks')
  # end
  #
  # def lock_path(lockfile)
  #   Rails.root.join(lock_dir, lockfile)
  # end

  def raise_lock_error(warn_only, lockfile)
    message = "Operation currently in progress. If you feel this is an error, delete #{lockfile} and retry."
    raise(LockError, message) unless warn_only
  end

end

