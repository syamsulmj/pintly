require "rails_helper"

RSpec.describe "Authentication gating", type: :request do
  let(:user) { create(:user, email: "oyen@cats.com", password: "oyen123") }

  context "when signed out" do
    it "redirects to the login page when visiting a protected route" do
      get root_path

      expect(response).to redirect_to(login_path)
      expect(flash[:alert]).to eq("Please sign in to continue")
    end
  end

  context "when signed in" do
    before { post login_path, params: { email: user.email, password: "oyen123" } }

    it "allows access to a protected route" do
      get root_path

      expect(response).to have_http_status(:ok)
    end
  end
end
