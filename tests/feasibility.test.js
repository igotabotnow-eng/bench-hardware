import {test} from 'node:test'; import assert from 'node:assert/strict'; import {checkPackage,samplePackage} from '../src/feasibility.js';
test('complete sample has no blockers',()=>assert.equal(checkPackage(samplePackage).filter(c=>!c.pass&&c.severity==='blocker').length,0));
test('portable player without battery is blocked',()=>{const p={...samplePackage,bom:samplePackage.bom.filter(b=>b.role!=='battery')};assert.equal(checkPackage(p).find(c=>c.label==='Portable power').pass,false)});
test('zero quantity battery does not satisfy power',()=>{const p=structuredClone(samplePackage);p.bom.find(b=>b.role==='battery').quantity=0;assert.equal(checkPackage(p).find(c=>c.label==='Portable power').pass,false)});
test('no transfer mechanism is blocked',()=>assert.equal(checkPackage({...samplePackage,transfer:''}).find(c=>c.label==='Song transfer described').pass,false));
test('missing finish is a warning',()=>{const c=checkPackage({...samplePackage,finish:''}).find(c=>c.label==='Enclosure finish specified');assert.equal(c.pass,false);assert.equal(c.severity,'warning')});
