import * as promotionModel from '../../models/promotionModel.js';

export const getAll = async (req,res,next)=>{
    try{
        const data=await promotionModel.findAll();

        res.json(data);
    }catch(err){
        next(err);
    }
};

export const getOne=async(req,res,next)=>{
    try{
        const data=await promotionModel.findById(req.params.id);

        res.json(data);
    }catch(err){
        next(err);
    }
};

export const create=async(req,res,next)=>{
    try{

        const id=await promotionModel.create(req.body);

        res.json({
            success:true,
            id
        });

    }catch(err){
        next(err);
    }
};

export const update=async(req,res,next)=>{
    try{

        await promotionModel.update(req.params.id,req.body);

        res.json({
            success:true
        });

    }catch(err){
        next(err);
    }
};

export const remove=async(req,res,next)=>{
    try{

        await promotionModel.remove(req.params.id);

        res.json({
            success:true
        });

    }catch(err){
        next(err);
    }
};