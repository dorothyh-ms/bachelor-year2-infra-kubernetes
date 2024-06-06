import express from "express";
import cors from 'cors';
const app = express();
app.use(cors({
    origin: 'http://127.0.0.1:5173/'
}));
const PORT = 8090;
function init() {
    app.get("/health", (req, res) => {
        res.status(200).json({
            message: "Working index route",
        });
    });
    app.listen(PORT, () => {
        console.log(`server is running on port ${PORT}`);
    });
}
init();
