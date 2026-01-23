class Artifact < ApplicationRecord
  belongs_to :project
  has_one_attached :upload
  acts_as_tenant :organization

  STATUSES = %w[pending processing complete failed].freeze

  after_initialize :set_default_status, if: :new_record?
  
  # Broadcast updates for real-time UI
  after_create_commit  -> { broadcast_prepend_to "project_#{project_id}_artifacts", target: "artifacts_list", partial: "artifacts/artifact", locals: { artifact: self, project: project } }
  after_update_commit  -> { broadcast_replace_to "project_#{project_id}_artifacts", target: "artifact_#{id}", partial: "artifacts/artifact", locals: { artifact: self, project: project } }
  after_destroy_commit -> { broadcast_remove_to "project_#{project_id}_artifacts", target: "artifact_#{id}" }

  private

  def set_default_status
    self.status ||= 'pending'
  end
end
