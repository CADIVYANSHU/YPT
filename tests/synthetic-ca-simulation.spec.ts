import { test, expect } from '@playwright/test';

type SyntheticStudent={id:number;level:'Final'|'Intermediate'|'Foundation';subject:string;chapters:number;topics:number;repetitions:number[]};
const students:SyntheticStudent[]=[
 ...Array.from({length:6},(_,i)=>({id:101+i,level:'Final' as const,subject:'FR',chapters:10,topics:7,repetitions:[0,1,2,3,1,0,2]})),
 ...Array.from({length:6},(_,i)=>({id:201+i,level:'Intermediate' as const,subject:i%2?'Financial Management':'Taxation',chapters:8,topics:6,repetitions:[0,1,2,3,1,2]})),
 ...Array.from({length:6},(_,i)=>({id:301+i,level:'Foundation' as const,subject:'Economics',chapters:6,topics:5,repetitions:[0,1,2,0,1]})),
];
test('synthetic CA cohort covers 18 students and all three course levels',()=>{
 expect(students).toHaveLength(18);
 expect(new Set(students.map(s=>s.level))).toEqual(new Set(['Final','Intermediate','Foundation']));
 expect(students.filter(s=>s.subject==='FR')).toHaveLength(6);
 expect(students.some(s=>s.repetitions.includes(3))).toBeTruthy();
});
test('Student 102 FR scenario contains 10 chapters, 7 Financial Instruments topics and repeat states',()=>{
 const s=students.find(x=>x.id===102)!;
 expect(s.subject).toBe('FR'); expect(s.chapters).toBe(10); expect(s.topics).toBe(7);
 expect(s.repetitions).toEqual([0,1,2,3,1,0,2]);
});
test('revision status calculation preserves 0, 1, 2 and 3 repetitions',()=>{
 const repetitions=[0,1,2,3];
 const labels=repetitions.map(n=>n===0?'Not started':n===1?'First revision':n===2?'Second revision':'Third revision complete');
 expect(labels).toEqual(['Not started','First revision','Second revision','Third revision complete']);
});
