require 'pry'


RSpec.describe OperationLocker do
  it "has a version number" do
    expect(OperationLocker::VERSION).not_to be nil
  end

  class SpecOperationLockingDummy
    extend OperationLocker

    def self.operation_with_lock(lockfile, warn_only: false)
      with_locking(lockfile, warn_only: warn_only) do
        sleep(1)
      end
    end
  end

  describe '#operation_locked?' do
    let(:lockfile) { 'file_locking_spec_operation_locked.lock' }

    it 'returns true if the operation is already running' do
      expect(SpecOperationLockingDummy.operation_locked?(lockfile)).to be_falsey
      Thread.new { SpecOperationLockingDummy.operation_with_lock(lockfile) }
      sleep 0.15  # avoid race condition
      expect(SpecOperationLockingDummy.operation_locked?(lockfile)).to be_truthy
    end

  end

  describe '#with_locking' do
    let(:lockfile) { 'file_locking_spec_with_locking.lock' }

    it 'raises an error if the operation is already running' do
      Thread.new { SpecOperationLockingDummy.operation_with_lock(lockfile) }
      sleep 0.15 # avoid race condition

      # expect(File.exist?(lockfile)).to be_truthy
      expect(SpecOperationLockingDummy.operation_locked?(lockfile)).to be_truthy
      expect { SpecOperationLockingDummy.operation_with_lock(lockfile) }.to raise_error(described_class::LockError)
    end

    context 'warn only' do
      let(:lockfile) { 'file_locking_spec_with_locking_warn_only.lock' }
      let(:rollbar_stub) { class_double('Rollbar').as_stubbed_const }

      it 'raises an error if the operation is already running' do
        Thread.new { SpecOperationLockingDummy.operation_with_lock(lockfile) }

        expect { SpecOperationLockingDummy.operation_with_lock(lockfile, warn_only: true) }.not_to raise_error
        sleep 0.15
      end
    end
  end

end
