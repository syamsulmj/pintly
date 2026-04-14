class SessionsController < ApplicationController
  layout "auth"
  skip_before_action :require_login, only: [ :login, :signup, :authenticate, :register ]

  def login
  end

  def authenticate
    user = User.find_by(email: params[:email])

    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to root_path, notice: "Signed in successfully"
    else
      flash.now[:alert] = "Invalid email or password"
      render :login, status: :unprocessable_content
    end
  end

  def signup
  end

  def register
    @user = User.new(user_params)

    if @user.save
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Welcome! Account created."
    else
      flash.now[:alert] = @user.errors.full_messages.to_sentence
      render :signup, status: :unprocessable_content
    end
  end

  def logout
    session.delete(:user_id)
    redirect_to login_path, notice: "Signed out"
  end

  private

  def user_params
    params.permit(:email, :name, :password)
  end
end
