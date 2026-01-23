class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
  
  set_current_tenant_through_filter
  before_action :set_tenant
  before_action :authenticate_user!
  
  def set_tenant
    set_current_tenant(current_user.organization) if current_user
  end
end
