# SaaS Project - Photo Collaboration Platform

A modern SaaS application for photo sharing and project collaboration built with Ruby on Rails.

## Features

- 🔐 User authentication with Devise
- 🏢 Multi-tenant organization management
- 📁 Project creation and collaboration
- 📧 Email invitations via SendGrid
- 💳 Payment integration with Razorpay
- ☁️ Image storage with Cloudinary
- ⚡ Background job processing with SolidQueue
- 👥 Team member invitations and roles
- 📊 Plan-based project limits

## Tech Stack

- **Framework**: Ruby on Rails 8.1.2
- **Database**: PostgreSQL (production), SQLite (development)
- **Authentication**: Devise
- **Email**: SendGrid
- **Storage**: Cloudinary
- **Payments**: Razorpay
- **Background Jobs**: SolidQueue
- **Multi-tenancy**: Acts As Tenant

## Getting Started

### Prerequisites

- Ruby 3.3.5
- Rails 8.1.2
- PostgreSQL (for production)
- Node.js (for asset compilation)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/sahilkapase/SAS_project.git
cd SAS_project
```

2. Install dependencies:
```bash
bundle install
```

3. Set up environment variables:
```bash
cp .env.example .env
# Edit .env with your credentials
```

4. Set up the database:
```bash
rails db:create db:migrate db:seed
```

5. Start the server:
```bash
rails server
```

## Deployment

This application is configured for deployment on Render.

See [Render Deployment Guide](docs/render_deployment_guide.md) for detailed instructions.

## Environment Variables

Required environment variables:
- `DATABASE_URL` - PostgreSQL connection string
- `RAILS_MASTER_KEY` - Rails credentials key
- `SENDGRID_API_KEY` - SendGrid API key
- `MAILER_HOST` - Your application domain
- `RAZORPAY_KEY_ID` - Razorpay key
- `RAZORPAY_KEY_SECRET` - Razorpay secret
- `CLOUDINARY_*` - Cloudinary credentials

## License

This project is proprietary and confidential.

## Author

Sahil Kapase
