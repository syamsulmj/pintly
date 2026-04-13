require "rails_helper"

RSpec.describe "ShortenedUrls", type: :request do
  let(:user) { create(:user) }

  before { post login_path, params: { email: user.email, password: "oyen123" } }

  describe "GET /shortened_urls/new" do
    it "renders the new link form" do
      get new_shortened_url_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Create a short link")
    end
  end

  describe "POST /shortened_urls" do
    context "with a valid HTTPS URL" do
      it "creates a new shortened URL for the current user" do
        expect {
          post shortened_urls_path, params: { shortened_url: { target_url: "https://example.com/some/path" } }
        }.to change(user.shortened_urls, :count).by(1)
      end

      it "redirects to root with a success notice" do
        post shortened_urls_path, params: { shortened_url: { target_url: "https://example.com" } }

        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to eq("Short URL created successfully")
      end
    end

    context "when target_url is blank" do
      it "does not create a record" do
        expect {
          post shortened_urls_path, params: { shortened_url: { target_url: "" } }
        }.not_to change(ShortenedUrl, :count)
      end

      it "re-renders the new form with a presence error" do
        post shortened_urls_path, params: { shortened_url: { target_url: "" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Create a short link")
        expect(flash.now[:alert]).to include("Target url can't be blank")
      end
    end

    context "when target_url has a non-HTTP scheme" do
      it "does not create a record" do
        expect {
          post shortened_urls_path, params: { shortened_url: { target_url: "ftp://example.com" } }
        }.not_to change(ShortenedUrl, :count)
      end

      it "re-renders the new form with a scheme error" do
        post shortened_urls_path, params: { shortened_url: { target_url: "ftp://example.com" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(flash.now[:alert]).to include("must be an HTTP or HTTPS URL")
      end
    end

    context "when target_url is a malformed string" do
      it "does not create a record" do
        expect {
          post shortened_urls_path, params: { shortened_url: { target_url: "not a real url" } }
        }.not_to change(ShortenedUrl, :count)
      end

      it "re-renders the new form with an invalid URL error" do
        post shortened_urls_path, params: { shortened_url: { target_url: "not a real url" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(flash.now[:alert]).to include("is not a valid URL")
      end
    end

    context "when target_url exceeds the length limit" do
      it "does not create a record" do
        long_url = "https://example.com/" + ("a" * 2048)

        expect {
          post shortened_urls_path, params: { shortened_url: { target_url: long_url } }
        }.not_to change(ShortenedUrl, :count)
      end
    end
  end

  describe "GET /shortened_urls/:id" do
    let(:shortened_url) { create(:shortened_url, user: user) }

    it "shows the shortened URL details" do
      get shortened_url_path(shortened_url)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(shortened_url.target_url)
    end

    it "returns 404 for a non-existent shortened URL" do
      get shortened_url_path(id: "nonexistent")

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when trying to access another user's shortened URL" do
      other_user = create(:user)
      other_shortened_url = create(:shortened_url, user: other_user)

      get shortened_url_path(other_shortened_url)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /shortened_urls/:id/edit" do
    let(:shortened_url) { create(:shortened_url, user: user) }

    it "renders the edit form for the user's shortened URL" do
      get edit_shortened_url_path(shortened_url)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit short link")
    end

    it "returns 404 when trying to edit another user's shortened URL" do
      other_user = create(:user)
      other_shortened_url = create(:shortened_url, user: other_user)

      get edit_shortened_url_path(other_shortened_url)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /shortened_urls/:id" do
    let(:shortened_url) { create(:shortened_url, user: user) }

    it "updates the target URL and redirects to the shortened URL page with a success notice" do
      patch shortened_url_path(shortened_url), params: { shortened_url: { target_url: "https://new-destination.com" } }

      expect(response).to redirect_to(shortened_url_path(shortened_url))
      expect(flash[:notice]).to eq("Short URL updated successfully")
      expect(shortened_url.reload.target_url).to eq("https://new-destination.com")
    end

    it "re-renders the edit form with errors if the update is invalid" do
      patch shortened_url_path(shortened_url), params: { shortened_url: { target_url: "invalid url" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Edit short link")
      expect(flash.now[:alert]).to include("is not a valid URL")
    end

    it "returns 404 when trying to update another user's shortened URL" do
      other_user = create(:user)
      other_shortened_url = create(:shortened_url, user: other_user)

      patch shortened_url_path(other_shortened_url), params: { shortened_url: { target_url: "https://new-destination.com" } }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /shortened_urls/:id" do
    let(:shortened_url) { create(:shortened_url, user: user) }

    it "soft deletes the shortened URL and redirects to root with a notice" do
      delete shortened_url_path(shortened_url)

      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq("Short URL deleted")
      expect(shortened_url.reload.deleted_at).not_to be_nil
    end

    it "returns 404 when trying to delete another user's shortened URL" do
      other_user = create(:user)
      other_shortened_url = create(:shortened_url, user: other_user)

      delete shortened_url_path(other_shortened_url)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "authentication" do
    it "redirects to login when accessing the form while signed out" do
      delete logout_path
      get new_shortened_url_path

      expect(response).to redirect_to(login_path)
    end
  end
end
