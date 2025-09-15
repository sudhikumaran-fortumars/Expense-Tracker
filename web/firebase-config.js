// Firebase configuration for web
const firebaseConfig = {
  apiKey: "AIzaSyBvOkBwJ1XqY8Q2K3L4M5N6O7P8Q9R0S1T",
  authDomain: "expense-tracker-1054975061782.firebaseapp.com",
  projectId: "expense-tracker-1054975061782",
  storageBucket: "expense-tracker-1054975061782.appspot.com",
  messagingSenderId: "1054975061782",
  appId: "1:1054975061782:web:abcdef1234567890abcdef"
};

// Initialize Firebase
firebase.initializeApp(firebaseConfig);

// Initialize Google Identity Services
window.onload = function () {
  google.accounts.id.initialize({
    client_id: '1054975061782-2oe4hcblt2g8dpbcq6egse7opnkru7nf.apps.googleusercontent.com',
    callback: handleCredentialResponse
  });
};

function handleCredentialResponse(response) {
  console.log("Encoded JWT ID token: " + response.credential);
}
