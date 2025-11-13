const functions = require("firebase-functions");
const nodemailer = require("nodemailer");

// Configure Gmail transporter
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "manjibersek@gmail.com", // ✅ your Gmail
    pass: "nsgu yhyt lqki zgpy", // ⚠️ Gmail App Password (not your real password)
  },
});

// Cloud Function to send OTP email
exports.sendOtpEmail = functions.https.onCall(async (data, context) => {
  const email = data.email;
  const otp = data.otp;

  const mailOptions = {
    from: "Personal App <manjibersek@gmail.com>",
    to: email,
    subject: "Your OTP Code",
    text: `Your verification code is ${otp}. It expires in 5 minutes.`,
  };

  try {
    await transporter.sendMail(mailOptions);
    console.log("✅ OTP sent to:", email);
    return { success: true };
  } catch (error) {
    console.error("❌ Error sending OTP:", error);
    return { success: false, error: error.message };
  }
});
