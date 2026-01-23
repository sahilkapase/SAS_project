function setupRazorpayCheckout() {
    // Check if we are on the registration page and have the Razorpay key
    var razorpayMeta = document.querySelector("meta[name='razorpay-key']");
    if (!razorpayMeta) return;

    console.log("Initializing Razorpay Checkout...");

    var razorpayKey = razorpayMeta.getAttribute("content");

    // Handle form submission
    var form = document.querySelector('.cc_form');
    if (form) {
        form.addEventListener('submit', function (event) {
            var planInput = document.querySelector('select[name="user[plan]"]');
            if (planInput && planInput.value === 'free') {
                return; // Allow default submission for free plan
            }
            event.preventDefault();

            // Validate form before opening Razorpay
            if (!validateForm()) {
                return; // Don't proceed if validation fails
            }

            // Disable button to prevent double click
            var submitButton = form.querySelector('input[type="submit"]');
            if (submitButton) submitButton.disabled = true;

            // Razorpay options
            var options = {
                "key": razorpayKey,
                "amount": 100000, // Amount in paise (100000 paise = ₹1000)
                "currency": "INR",
                "name": "projectApp",
                "description": "Premium Membership",
                "image": "/favicon.ico", // Optional: Your app logo
                "handler": function (response) {
                    // Payment successful - handle the response
                    console.log("Payment successful!", response);
                    razorpayPaymentHandler(response.razorpay_payment_id);
                },
                "prefill": {
                    "email": document.querySelector('input[type="email"]').value
                },
                "theme": {
                    "color": "#6366f1"
                },
                "modal": {
                    "ondismiss": function () {
                        // User closed the payment modal
                        console.log("Payment cancelled by user");
                        var errorElement = document.getElementById('payment-errors');
                        if (errorElement) {
                            errorElement.textContent = 'Payment cancelled. Please try again.';
                        }
                        if (submitButton) submitButton.disabled = false;
                    }
                }
            };

            // Create Razorpay instance and open checkout
            var rzp = new Razorpay(options);

            rzp.on('payment.failed', function (response) {
                // Payment failed
                console.error("Payment failed!", response.error);
                var errorElement = document.getElementById('payment-errors');
                if (errorElement) {
                    errorElement.textContent = response.error.description || 'Payment failed. Please try again.';
                }
                if (submitButton) submitButton.disabled = false;
            });

            rzp.open();
        });
    }

    // Validate form fields
    function validateForm() {
        var emailField = document.querySelector('input[type="email"]');
        var passwordField = document.querySelector('input[id$="_password"]');
        var passwordConfirmationField = document.querySelector('input[id$="_password_confirmation"]');
        var errorElement = document.getElementById('payment-errors');

        // Clear previous errors
        if (errorElement) {
            errorElement.textContent = '';
        }

        // Email validation
        if (!emailField || !emailField.value.trim()) {
            showError('Please enter your email address');
            emailField.focus();
            return false;
        }

        // Basic email format validation
        var emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        if (!emailRegex.test(emailField.value)) {
            showError('Please enter a valid email address');
            emailField.focus();
            return false;
        }

        // Password validation
        if (!passwordField || !passwordField.value) {
            showError('Please enter a password');
            passwordField.focus();
            return false;
        }

        // Check minimum password length (usually 6 characters for Devise)
        if (passwordField.value.length < 6) {
            showError('Password must be at least 6 characters long');
            passwordField.focus();
            return false;
        }

        // Password confirmation validation
        if (!passwordConfirmationField || !passwordConfirmationField.value) {
            showError('Please confirm your password');
            passwordConfirmationField.focus();
            return false;
        }

        // Check if passwords match
        if (passwordField.value !== passwordConfirmationField.value) {
            showError('Password and confirmation do not match');
            passwordConfirmationField.focus();
            return false;
        }

        return true;
    }

    // Show error message
    function showError(message) {
        var errorElement = document.getElementById('payment-errors');
        if (errorElement) {
            errorElement.textContent = message;
            errorElement.scrollIntoView({ behavior: 'smooth', block: 'center' });
        } else {
            alert(message);
        }
    }

    // Submit the form with the payment ID
    function razorpayPaymentHandler(paymentId) {
        console.log("Adding payment ID to form:", paymentId);

        var form = document.querySelector('.cc_form');

        // Insert the payment ID into the form so it gets submitted to the server
        var hiddenInput = document.createElement('input');
        hiddenInput.setAttribute('type', 'hidden');
        hiddenInput.setAttribute('name', 'payment[razorpay_payment_id]');
        hiddenInput.setAttribute('value', paymentId);
        form.appendChild(hiddenInput);

        // Submit the form
        form.submit();
    }
}

$(document).on('turbo:load', setupRazorpayCheckout);
$(document).ready(setupRazorpayCheckout);