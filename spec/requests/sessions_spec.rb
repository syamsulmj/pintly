require "rails_helper"

RSpec.describe "Sessions", type: :request do
  let(:user) { create(:user, email: "oyen@cats.com", password: "oyen123") }

  describe "GET /login" do
    it "renders the login form" do
      get login_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sign in")
    end
  end

  describe "POST /login" do
    context "with valid credentials" do
      it "signs the user in and redirects to root" do
        post login_path, params: { email: user.email, password: "oyen123" }

        expect(response).to redirect_to(root_path)
        expect(session[:user_id]).to eq(user.id)
        expect(flash[:notice]).to eq("Signed in successfully")
      end
    end

    context "with a wrong password" do
      it "renders the login form with an alert" do
        post login_path, params: { email: user.email, password: "wrongpass" }

        expect(response).to have_http_status(:unprocessable_content)
        expect(session[:user_id]).to be_nil
        expect(flash.now[:alert]).to eq("Invalid email or password")
      end
    end

    context "with an email that doesn't exist" do
      it "renders the login form with an alert" do
        post login_path, params: { email: "ghost@cats.com", password: "oyen123" }

        expect(response).to have_http_status(:unprocessable_content)
        expect(session[:user_id]).to be_nil
        expect(flash.now[:alert]).to eq("Invalid email or password")
      end
    end
  end

  describe "GET /signup" do
    it "renders the signup form" do
      get signup_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sign up")
    end
  end

  describe "POST /signup" do
    context "with valid params" do
      let(:params) do
        {
          email: "new@cats.com",
          name: "New Cat",
          password: "secret123",
        }
      end

      it "creates a new user" do
        expect { post signup_path, params: params }.to change(User, :count).by(1)
      end

      it "signs the new user in and redirects to root" do
        post signup_path, params: params

        new_user = User.find_by(email: "new@cats.com")
        expect(response).to redirect_to(root_path)
        expect(session[:user_id]).to eq(new_user.id)
        expect(flash[:notice]).to eq("Welcome! Account created.")
      end
    end

    context "with invalid params" do
      it "does not create a user when email is missing" do
        expect {
          post signup_path, params: { name: "No Email", password: "secret123" }
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(session[:user_id]).to be_nil
        expect(flash.now[:alert]).to be_present
      end

      it "does not create a user when password is too short" do
        expect {
          post signup_path, params: { email: "short@cats.com", name: "Short", password: "123" }
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(flash.now[:alert]).to include("Password")
      end

      it "does not create a user when email is already taken" do
        user # ensure the user exists first

        expect {
          post signup_path, params: { email: user.email, name: "Duplicate", password: "secret123" }
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(flash.now[:alert]).to include("Email")
      end
    end
  end

  describe "DELETE /logout" do
    before { post login_path, params: { email: user.email, password: "oyen123" } }

    it "clears the session and redirects to the login page" do
      delete logout_path

      expect(response).to redirect_to(login_path)
      expect(session[:user_id]).to be_nil
      expect(flash[:notice]).to eq("Signed out")
    end
  end
end
