require "test_helper"

class ProjectInvitationsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get project_invitations_index_url
    assert_response :success
  end

  test "should get new" do
    get project_invitations_new_url
    assert_response :success
  end

  test "should get create" do
    get project_invitations_create_url
    assert_response :success
  end

  test "should get show_accept" do
    get project_invitations_show_accept_url
    assert_response :success
  end

  test "should get accept" do
    get project_invitations_accept_url
    assert_response :success
  end

  test "should get reject" do
    get project_invitations_reject_url
    assert_response :success
  end

  test "should get destroy" do
    get project_invitations_destroy_url
    assert_response :success
  end
end
