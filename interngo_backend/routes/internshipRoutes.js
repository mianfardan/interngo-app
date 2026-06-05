const router  = require('express').Router();
const auth    = require('../middleware/auth');
const ctrl    = require('../controllers/internshipController');

router.get('/',      ctrl.getInternships);

// PLACE THIS BEFORE /:id
router.get('/provider/mine', auth, ctrl.getProviderInternships);

router.get('/:id',  ctrl.getInternshipById);
router.post('/',    auth, ctrl.createInternship);
router.delete('/:id', auth, ctrl.deleteInternship);

module.exports = router;