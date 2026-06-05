const router = require('express').Router();
const auth   = require('../middleware/auth');
const ctrl   = require('../controllers/applicationController');
router.post('/',             auth, ctrl.applyInternship);
router.get('/my',            auth, ctrl.getMyApplications);
router.get('/provider',      auth, ctrl.getProviderApplications);
router.patch('/:id/status',  auth, ctrl.updateApplicationStatus);
module.exports = router;
