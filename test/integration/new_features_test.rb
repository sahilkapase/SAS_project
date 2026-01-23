require "test_helper"

class NewFeaturesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "sign up with organization and plan" do
    get new_user_registration_path
    assert_response :success

    assert_difference ["User.count", "Organization.count"] do
      post user_registration_path, params: {
        user: {
          email: "neworg@test.com",
          password: "password123",
          password_confirmation: "password123",
          organization_name: "Test Org",
          plan: "free"
        }
      }
    end
    
    assert_redirected_to root_path
    user = User.last
    assert_equal "Test Org", user.organization.name
    assert_equal "free", user.plan
  end

  test "free plan project limit" do
    org = Organization.create(name: "Limit Test Org")
    user = User.create(email: "limit@test.com", password: "password", password_confirmation: "password", organization: org, plan: "free", confirmed_at: Time.now)
    
    post new_user_session_path, params: { user: { email: user.email, password: "password" } }
    follow_redirect!

    # Create 1st project
    assert_difference "Project.count" do
      post projects_path, params: { project: { title: "Project 1", details: "Details", expected_completion_date: Date.today } }
    end
    assert_redirected_to project_path(Project.last)

    # Try 2nd project
    assert_no_difference "Project.count" do
      post projects_path, params: { project: { title: "Project 2", details: "Details" } }
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_match "Limit reached", response.body
  end

  test "artifact upload enqueues job" do
    org = Organization.create(name: "Artifact Org")
    user = User.create(email: "artifact@test.com", password: "password", password_confirmation: "password", organization: org, plan: "amaze", confirmed_at: Time.now)
    project = Project.create(title: "P1", organization: org)
    
    post new_user_session_path, params: { user: { email: user.email, password: "password" } }
    follow_redirect!

    assert_enqueued_with(job: ArtifactJob) do
      post project_artifacts_path(project), params: { artifact: { upload: fixture_file_upload("test/fixtures/files/test_image.jpg", "image/jpeg"), name: "Test Artifact" } }
    end
    
    assert_redirected_to project_path(project)
    follow_redirect!
    assert_match "Artifact uploaded", response.body
  end
  
  test "member invitation adds user to org" do
    org = Organization.create(name: "Invite Org")
    user = User.create(email: "inviter@test.com", password: "password", password_confirmation: "password", organization: org, plan: "free", confirmed_at: Time.now)
    
    post new_user_session_path, params: { user: { email: user.email, password: "password" } }
    follow_redirect!
    
    assert_difference "User.count" do
        post members_path, params: { user: { email: "invited@test.com" } }
    end
    
    invited = User.last
    assert_equal "invited@test.com", invited.email
    assert_equal org, invited.organization
    assert_equal "free", invited.plan
  end

  test "home page displays organization and projects" do
    org = Organization.create(name: "HomeTest Org")
    user = User.create(email: "home@test.com", password: "password", password_confirmation: "password", organization: org, plan: "amaze", confirmed_at: Time.now)
    project = Project.create(title: "Home Project", organization: org, details: "Details")
    
    post new_user_session_path, params: { user: { email: user.email, password: "password" } }
    follow_redirect!
    
    get root_path
    assert_response :success
    assert_match "Home Project", response.body
  end

  test "existing user invitation flow" do
    # 1. Setup: User A (Inviter) and User B (Invitee) with different Orgs
    org_a = Organization.create(name: "Org A")
    user_a = User.create(email: "a@test.com", password: "password", password_confirmation: "password", organization: org_a, plan: "amaze", confirmed_at: Time.now)
    
    org_b = Organization.create(name: "Org B")
    user_b = User.create(email: "b@test.com", password: "password", password_confirmation: "password", organization: org_b, plan: "free", confirmed_at: Time.now)

    # 2. User A invites User B
    post new_user_session_path, params: { user: { email: user_a.email, password: "password" } }
    follow_redirect!
    
    assert_difference "Invitation.count" do
      post members_path, params: { user: { email: user_b.email } }
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_match "Invitation sent", response.body
    
    # 3. User B logs in and accepts invitation
    delete destroy_user_session_path # Sign out A
    
    post new_user_session_path, params: { user: { email: user_b.email, password: "password" } }
    follow_redirect!
    
    get invitations_path
    assert_response :success
    assert_match "Invitation to join Org A", response.body
    
    invitation = Invitation.last
    put accept_invitation_path(invitation)
    assert_redirected_to root_path
    follow_redirect!
    assert_match "You have joined Org A", response.body
    
    # 4. Verify User B is now in Org A
    user_b.reload
    assert_equal org_a, user_b.organization
  end
end
